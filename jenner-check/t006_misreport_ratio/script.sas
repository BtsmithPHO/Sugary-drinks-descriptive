/* Adapted from "Step 2 Misreporting code_adults FROM RDC.sas"
   (BtsmithPHO/Sugary-drinks-descriptive), the energy-intake-ratio
   misreporter classification (lines 505-577): combine the IOM- and
   USDA-based Estimated Energy Requirement (EER) datasets, compute each
   respondent's reported-to-estimated energy ratio, and classify them as
   under-reporters / plausible reporters / over-reporters. Original reads
   from cchs.Hs_nci-derived EER/EER1 datasets built earlier in the same
   script (from a restricted CCHS 2015 Nutrition PUMF network share).
   Here EER and EER1 are built inline as small standalone datasets with
   the columns this section needs (ADM_RNO, SUPPID, DHH_AGE, MBMI,
   FSDDEKC, EER/EER1), so the merge/rename/ratio/classification logic
   below runs unmodified. */

data EER;
	input ADM_RNO $ SUPPID DHH_AGE MBMI FSDDEKC EER;
	datalines;
F001 1 34 1 1850 1950
F002 1 47 2 2900 1900
F003 1 55 1  950 1980
F004 1 29 3 2450 1870
F005 1 62 0 1600 1750
;
run;

data EER1;
	input ADM_RNO $ SUPPID EER1;
	datalines;
F001 1 2000
F002 1 2200
F003 1 1800
F004 1 2400
F005 1 1600
;
run;

*COMPARE*;
PROC MEANS DATA=EER1;
VAR EER1; RUN;
*LOWER MEAN THAN THE OTHER DATASET*;

PROC MEANS DATA=EER;
VAR EER; RUN;

*COMBINE TWO DATASETS*;

DATA EER; SET EER;
EERIOM =EER; RUN;

DATA EER; SET EER;
RENAME EER = EERFINAL; RUN;

DATA EER1; SET EER1;
EERUSDA =EER1; RUN;

DATA EER1; SET EER1;
RENAME EER1 = EERFINAL; RUN;

PROC SORT DATA=EER1; BY ADM_RNO SUPPID; RUN;
PROC SORT DATA=EER; BY ADM_RNO SUPPID; RUN;

DATA EERFINAL; MERGE EER1 EER; BY ADM_RNO SUPPID; RUN;

PROC FREQ DATA=EERFINAL; TABLE EERFINAL; RUN;

*REMOVE UNDERWEIGHT;
DATA EERFINAL; SET EERFINAL;
IF MBMI=0 THEN DELETE; RUN;

PROC FREQ DATA=EERFINAL; TABLE MBMI;
RUN;

*NOW LET'S DO REPORTERS FOR >19Y*;
DATA Eerfinal; SET Eerfinal;
ERATIO=FSDDEKC /EERFINAL;
RUN;

* EVERYTHING LOOKS GOOD;
*NOW LET'S DO REPORTERS FOR >19Y*;
DATA Eerfinal; SET Eerfinal;
IF ERATIO < 0.7 AND DHH_AGE=> 12 THEN REPORTERS=1;
IF ERATIO > 1.42 AND DHH_AGE=> 12  THEN REPORTERS=3;
IF 0.7=<ERATIO=<1.42 AND DHH_AGE=> 12 THEN REPORTERS=2;
RUN;

PROC SORT DATA=Eerfinal; BY REPORTERS; RUN;
PROC FREQ DATA=Eerfinal; TABLE REPORTERS; RUN;
*LOOKS GOOD*;

PROC PRINT DATA=Eerfinal;
	VAR ADM_RNO DHH_AGE FSDDEKC EERFINAL ERATIO REPORTERS;
RUN;
