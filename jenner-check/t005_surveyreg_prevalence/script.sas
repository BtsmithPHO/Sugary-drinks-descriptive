/* Adapted from "POPULATION_SD SSB JUICE unadjust.sas"
   (BtsmithPHO/Sugary-drinks-descriptive). Original reads
   baseline.baseline_1day from a restricted network share (a permanent
   dataset the repo's own Step 1-4 pipeline builds from CCHS 2015
   Nutrition PUMF). Here FINAL1 is built inline from synthetic survey
   respondents with the same columns the analysis needs (AGE_GROUP
   source dhh_age, DHH_SEX, SCBYES/SSBYES/JUICEYES, wts_p, and a
   bootstrap replicate-weight system bsw1-bsw500 for the BRR variance
   method), so the repo's own PROC SURVEYREG calls run unmodified against
   it. ODS RTF (a Windows-share output path in the original) is dropped;
   the listing below is the procedure's normal PROC PRINT/PROC SURVEYREG
   report. */

data FINAL0;
	input ADM_RNO $ dhh_age DHH_SEX SCBYES SSBYES JUICEYES wts_p;
	datalines;
E001 8  1 100 100 0   612.4
E002 15 2 0   0   100 745.1
E003 34 1 100 0   0   901.7
E004 47 2 100 100 100 588.9
E005 62 1 0   0   0   1023.5
E006 22 2 100 0   0   677.3
;
run;

/* Bootstrap replicate weight system bsw1-bsw500, generated the way CCHS
   PUMF ships it: 500 columns per respondent, one per replicate. Values
   here are a deterministic perturbation of wts_p (a fixed sine-based
   wobble, not a random draw) so VARMETHOD=BRR has a real replicate
   structure to work from and the captured run stays reproducible. */
data FINAL1;
	set FINAL0;
	array bsw{500} bsw1-bsw500;
	do i = 1 to 500;
		bsw{i} = round(wts_p * (1 + 0.3 * sin(i + _n_)), 0.1);
	end;
	drop i;

	if 2 <= dhh_age <= 18 then AGE_GROUP="KIDS";
	if dhh_age>=19 then AGE_GROUP="ADULTS";
RUN;

TITLE1 'OUTCOMES = SUGARY DRINK CONSUMPTION
PREDICTOR = SUBGROUPS (M/F 2-18 19+ YEARS)';

TITLE2 'OUTCOME - PREVALENCE OF SCB INTAKE';
TITLE3 'DOMAIN = AGE_GROUP*DHH_SEX';
PROC SURVEYREG DATA=FINAL1 VARMETHOD=BRR;
	CLASS AGE_GROUP   ;
	MODEL SCBYES = AGE_GROUP   / solution anova clparm;
	DOMAIN AGE_GROUP*DHH_SEX;
	lsmeans AGE_GROUP / means cl;
	weight wts_p;
	repweights bsw1-bsw500;
run;

TITLE1 'OUTCOMES = SUGAR SWEETENED BEVERAGE CONSUMPTION
PREDICTOR = SUBGROUPS (M/F 2-18 19+ YEARS)';

TITLE2 'OUTCOME - PREVALENCE OF SSB INTAKE';
TITLE3 'DOMAIN = AGE_GROUP*DHH_SEX';
PROC SURVEYREG DATA=FINAL1 VARMETHOD=BRR;
	CLASS AGE_GROUP   ;
	MODEL SSBYES = AGE_GROUP   / solution anova clparm;
	DOMAIN AGE_GROUP*DHH_SEX;
	lsmeans AGE_GROUP / means cl;
	weight wts_p;
	repweights bsw1-bsw500;
run;

TITLE1 'OUTCOMES = 100% JUICE CONSUMPTION
PREDICTOR = SUBGROUPS (M/F 2-18 19+ YEARS)';

TITLE2 'OUTCOME - PREVALENCE OF JUICE INTAKE';
TITLE3 'DOMAIN = AGE_GROUP*DHH_SEX';
PROC SURVEYREG DATA=FINAL1 VARMETHOD=BRR;
	CLASS AGE_GROUP   ;
	MODEL JUICEYES = AGE_GROUP   / solution anova clparm;
	DOMAIN AGE_GROUP*DHH_SEX;
	lsmeans AGE_GROUP / means cl;
	weight wts_p;
	repweights bsw1-bsw500;
run;
