/* Adapted from "Step 1 SD Derivation_2day recalls" (BtsmithPHO/Sugary-drinks-descriptive).
   Original reads cchs.FID / cchs.FRL from a restricted network share
   (CCHS 2015 Nutrition PUMF). Here FID_FRL is built inline from
   synthetic food-intake records with the same columns the script derives
   from (FID_CDE, FID_RC1-3, FID_SUG, FID_WTG, FID_EKC), so the original
   SSB/SCB/CDE_NEW classification logic below runs unmodified. */

data FID_FRL;
	input ADM_RNO $ SUPPID SEQID FID_CDE FID_RC1 FID_RC2 FID_RC3 FID_SUG FID_WTG FID_EKC;
	datalines;
A001 1 1 2854 9999996 9999996 9999996 12.400 355.000 148.000
A001 1 2 1632  9999996 9999996 9999996 45.500 500.000 210.000
A002 1 1 2929 9999996 9999996 9999996 8.200 240.000 90.000
A002 1 2 61    9999996 9999996 9999996 0.000 250.000 120.000
A003 1 1 5962  9999996 9999996 9999996 22.000 355.000 100.000
A003 1 2 2914  9999996 9999996 9999996 4.500 237.000 15.000
A004 1 1 2853  9999996 9999996 9999996 0.000 355.000 5.000
A004 1 2 4780  9999996 9999996 9999996 6.100 200.000 60.000
A005 1 1 2856  2856 9999996 9999996 13.100 355.000 150.000
A005 1 2 99999.999999 9999996 9999996 9999996 99999.999995 99999.999999 5.000
;
run;

/*******************************************************************
Remove double counting from appended file***************************
********************************************************************/
data FID_FRL;
	set FID_FRL;
	double=0;
	if FID_CDE = FID_RC1 then double=1;
	if FID_CDE = FID_RC2 then double=1;
	if FID_CDE = FID_RC3 then double=1;
run;

proc freq data=FID_FRL;
	table double;
run;

data FID_FRL;
	set FID_FRL (where=(double=0));
run;

/*data set with no double counting*/

data FID_FRL;
	set FID_FRL;
	if FID_RC1=9999996 and FID_RC2=9999996 and FID_RC3=9999996 then CDE_NEW=FID_CDE; else
	/*take out sugary drinks from alcoholic beverages*/
	if FID_RC1 in (2835 2841 2842 2843 2844 2845 2846 2848 2849 2850 2851 2852 2924 2925 2936 2937 2943 2952 2966
	2977 2978 5294 5552 5611 6705 6707 7182 403959 502486 502487 502488 502489 502490 502491 502492 502493 502494 502495 502496
	502497 502498 502499 502500 502501 502502 502503 502504 502505 502506 502507 502508 502509 502510 502511 502512 502513 502514
	502515 502516 502517 502518 502519 502520 502521 502522 504148 504224 504268 504390 504412 505192 505193 505194 505195 505196
	505197 505198 505199 505200 505201 505202) then CDE_NEW=FID_CDE; else
	if FID_RC1 ne 9999996 then CDE_NEW=FID_RC1;

run;

/**************************************************************************************************
CREATING SCB variables ****************************************************************************
***************************************************************************************************/

data SCB_FID_FRL;
	set FID_FRL;

	SSB=0; FREESUG=0; SCB=0; SUGARFRUIT=0; SUGARMILK=0; SUGARPOP=0; SUGARCOFFEE=0; SUGARTEA=0; SUGARSPORTS=0;
	SUGARENERGY=0; SUGARVITAMINWATER=0; SUGARPLANT=0; SUGARYOGURT=0; SUGARSMOOTHIE=0; SUGARHOTCHOC=0;
	SSBCAT=0;

*account for missing weight and energy information;
	if fid_sug in(99999.999995,99999.999999) then fid_sug=.;
	if fid_wtg = 99999.999999 then fid_wtg=.;
	if fid_ekc in(99999.999995,99999.999999) then fid_ekc=.;

/****** 100% fruit juice ******/
/* var name: FREESUG (1 - yes, 0 - no)*/

	if CDE_NEW in
	(1485 1495 1497 1572 1576 1589 1590 1591 1594 1595 1619 1620 1622 1624 1631 1632 1657 1659 1673 1716 1723 1725 1752 1754 2312 2464 2473
	2868 5287 5389 5472 5586 5593 6203 6287 6440 6660 6661 7051 7224 7419 7421 7573 404283 501855 501857 501862 501866 501927 502123 504002
	504189 504190 504388 504477 504478 504731 504732 505135)


	then do; FREESUG=1; end;
	else do; FREESUG=0; end;

/****** SUGAR SWEETENED FRUIT DRINK ******/
/* var name: SSB (1 - yes, 0- no)
var name: SUGARFRUIT (1 - fruit drink, 0 - not fruit drink)
var name: SSBCAT=1*/

	if CDE_NEW in
	(1570 1625 1629 1644 1652 1694 1717 1720 2885 2889 2893 2895 2904 2922 2940 2954 2955 2956 2958 2959 2960 2961 2965 2967 2968 2969 2972 2974 2976 2981 2983
	5424 5628 6204 6205 6437 6470 6662 7055 7070 7230 404292 501853 501935 501936 501937 501940 501941 502464 502465 502468 502469 502470 502472 502479 502480
	504387 504510 504558 504686 504733 504734 504735 505134 505188 505189)

	then do; SSB=1; SUGARFRUIT=1; SSBCAT=1; end;
	else do SUGARFRUIT=0; end;

/****** SUGAR SWEETENED SODA ******/
/* var name: SSB (1 - yes, 0- no)
var name: SUGARPOP (1 - soft drink, 0 - not soft drink)
var name: SSBCAT=3
*/
	if CDE_NEW in
	(2854 2855 2856 2857 2858 2859 2860 2861 2920 4980 5288 5293 7429)

	then do; SSB=1; SUGARPOP=1; SSBCAT=3; end;
	else do; SUGARPOP=0; end;

/****** SUGAR SWEETENED COFFEE ******/
/* var name: SSB (1 - yes, 0- no)
var name: SUGARCOFFEE (1 - coffee drink, 0 - not coffee drink)
var name: SSBCAT=4
*/

	if CDE_NEW in
	(2928 2929 2930 502439 502440 502441 504363 504386 504722 504729 504847 505183)

	then do; SSB=1; SUGARCOFFEE=1; SSBCAT=4; end;
	else do; SUGARCOFFEE=0;end;

/****** SUGAR SWEETENED TEA ******/
/* var name: SSB (1 - yes, 0- no)
var name: SUGARTEA (1 - tea drink, 0 - not tea drink)
var name: SSBCAT=5
*/

	if CDE_NEW in
	(2914 2915 4908 5291 6703 502452 502453 502454 502456 504730)

	then do; SSB=1; SUGARTEA=1; SSBCAT=5;  end;
	else do; SUGARTEA=0; end;

/****** SUGAR SWEETENED SPORTS DRINK ******/
/* var name: SSB (1 - yes, 0- no)
var name: SUGARSPORTS (1 - sports drink, 0 - not sports drink)
var name: SSBCAT=6
*/

	if CDE_NEW in
	(5962 5963)

	then do; SSB=1; SUGARSPORTS=1; SSBCAT=6; end;
	else do; SUGARSPORTS=0;end;

/****** SUGAR SWEETENED PLANT-BASED BEV ******/
/* var name: SSB (1 - yes, 0- no)
var name: SUGARPLANT (1 - plant drink, 0 - not plant drink)
var name: SSBCAT=9
*/

	if CDE_NEW in
	(4780 5241 5429 6329 6331 6332 6666 6720 6784 7225 7226 7478 7480 7570)

	then do; SSB=1; SUGARPLANT=1; SSBCAT=9; end;
	else do SUGARPLANT=0; end;

/******CREATING SCB VAR *********/
/*var name: SCB (1 - yes, 0- no);*/

	if freesug = 1 or SSB=1 then do; SCB =1; end;
	else if freesug=0 and SSB=0 then do; SCB=0; end;

run;

proc freq data=SCB_FID_FRL;
	table SSBCAT SCB SSB FREESUG;
run;

proc sort data=SCB_FID_FRL; by ADM_RNO SUPPID SEQID; run;

proc print data=SCB_FID_FRL(obs=10);
	var ADM_RNO CDE_NEW SSB SCB SSBCAT FID_SUG FID_EKC;
run;
