/* Adapted from "Step 4 Household and Merge_2 day recalls.sas"
   (BtsmithPHO/Sugary-drinks-descriptive). Original reads cchs.hs_nci
   from a restricted network share (CCHS 2015 Nutrition PUMF) and merges
   with OUTPUT.STEP2_MISREPORTADULTS_NCI / OUTPUT.STEP3_MISREPORTCHILDREN_NCI
   permanent datasets built by the repo's earlier steps. Here hs_nci and
   the two misreport datasets are built inline from synthetic records with
   the same columns (INCDRCA, EDUDH07/EDUGH07, FSCDHFS2, ADM_RNO, SUPPID,
   DHH_AGE, DHH_SEX, R24FLOW, FSDDEKC, WHC_05), so the income/education/
   food-security derivation, exclusion cascade, subgroup labeling, and the
   PROC DATASETS append + merge below run unmodified. */

data hs_nci;
	input ADM_RNO $ SUPPID DHH_AGE DHH_SEX INCDRCA EDUGH07 FSCDHFS2 R24FLOW FSDDEKC WHC_05;
	datalines;
D001 1 34 1 2  3 2 1850 2
D002 1 41 2 6  2 2 2100 2
D003 1 9  1 4  4 2 1400 2
D004 1 13 2 8  1 2 1700 2
D005 1 55 1 10 3 2 1950 2
D006 1 62 2 1  9 2 1600 2
;
run;

data hs1;
	set hs_nci;

/*Household Income Adequacy Quintiles
	NOTE: PUMF FILES HAVE n=23 NOT STATED SO WILL NEED TO REMOVE
	MASTER/SHARE FILE DOES NOT HAVE ANY MISSING*/
	H_INC=0;
	if INCDRCA in (1,2) then H_INC=1; else
	if INCDRCA in (3,4) then H_INC=2; else
	if INCDRCA in (5,6) then H_INC=3; else
	if INCDRCA in (7,8) then H_INC=4; else
	if INCDRCA in (9,10) then H_INC=5; else
	if INCDRCA = 99 then H_INC=99;

	if EDUGH07 = 9 then EDUGH07 =99;

	if FSCDHFS2 =0 THEN FOODSEC_2LEV=2;
	IF FSCDHFS2 IN (1,2) THEN FOODSEC_2LEV=1;
	IF FSCDHFS2= 9 THEN FOODSEC_2LEV=99;
RUN;

proc freq data= hs1;
	table FOODSEC_2LEV H_INC EDUGH07;
run;

/* recoding N's for exclusion criteria to arrive at final sample - OVERALL POPULATION */

data hs1_remove;
	set hs1;
	if dhh_age < 2 then delete;
run;

data hs1_remove;
	set hs1_remove;
	if R24FLOW=1 then delete;
run;

data hs1_remove;
	set hs1_remove;
	if FSDDEKC=0 then delete;
run;

data hs1_remove;
	set hs1_remove;
	if WHC_05=1 then delete;
run;

DATA hs1_remove;
	SET hs1_remove;
	IF H_INC=99 THEN DELETE;
RUN;
DATA hs1_remove;
	SET hs1_remove;
	IF EDUGH07=99 THEN DELETE;
RUN;

DATA hs1_remove;
	SET hs1_remove;
	IF FOODSEC_2LEV=99 THEN DELETE;
RUN;

PROC FREQ DATA=hs1_remove;
	TABLE EDUGH07 FOODSEC_2LEV H_INC;
RUN;

*CREATE SUBGROUP (AGE/SEX), EXPOSURE LEVELS (FOOD SECURE 2 LEVELS NOW) AND TRANSFORMED OUTCOMES FOR REGRESSIONS;

data hs_final;
	set hs1_remove;

	IF 2 LE DHH_AGE  LE 18 THEN DO; KIDS=1; sex_age="kids"; END;
	IF 19 LE DHH_AGE THEN DO; ADULTS=1; SEX_AGE="ADULTS"; END;

	IF DHH_SEX=1 AND KIDS=1 THEN AGESEX="MALE, 2-18";
	IF DHH_SEX=2 AND KIDS=1 THEN AGESEX="FEMALE, 2-18";
	IF DHH_SEX=1 AND ADULTS=1 THEN AGESEX="MALE, 19+";
	IF DHH_SEX=2 AND ADULTS=1 THEN AGESEX="FEMALE, 19+";

run;

/*****************************************
MERGE WITH MISREPORT FILE (permanent datasets from the repo's Step 2 / Step 3)
******************************************/

DATA CHILDREN;
	input ADM_RNO $ SUPPID REPORTERS;
	datalines;
D003 1 1
D004 1 2
;
run;

DATA ADULTS;
	input ADM_RNO $ SUPPID REPORTERS;
	datalines;
D001 1 3
D002 1 1
D005 1 2
D006 1 .
;
run;

PROC DATASETS;
	APPEND BASE=ADULTS
	DATA=CHILDREN;
RUN;

DATA MISREPORTALL_NCI;
	SET ADULTS;
RUN;

PROC SORT DATA=MISREPORTALL_NCI; BY ADM_RNO SUPPID ; RUN;

DATA HS_MISREPORT;
	MERGE  hs_final (IN=A) MISREPORTALL_NCI (IN=B);
	BY ADM_RNO SUPPID;
	IF A;

RUN;

DATA HS_MISREPORT;
	SET HS_MISREPORT;
	IF REPORTERS=. THEN MISREPORTERS=0.99; *MISSING STILL COUNTED;

	IF REPORTERS=1 THEN MISREPORTERS=1;*UNDEREPORT;

	IF REPORTERS=2 THEN MISREPORTERS=3;*PLAUSIBLE - SO IT IS REFERENCE;

	IF REPORTERS=3 THEN MISREPORTERS=2; *OVERREPORT;

RUN;

PROC PRINT DATA=HS_MISREPORT;
	VAR ADM_RNO AGESEX H_INC EDUGH07 FOODSEC_2LEV MISREPORTERS;
RUN;
