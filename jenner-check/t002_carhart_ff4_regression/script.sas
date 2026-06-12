/* Carhart Four-Factor Model - Portfolio Regression (Table 3 replication)
   Source: Carhart4FactorModel.sas - PROC RANK + PROC REG with Carhart 4 factors
   Mock monthly return and factor data substituted for external LIBNAME datasets */

/* Mock annual returns for portfolio ranking (replaces annret built from monthlyreturn) */
data annret;
input CRSP_FUNDNO year annret;
datalines;
1001 1997 0.2341
1001 1998 0.1856
1001 1999 0.3102
1002 1997 0.0812
1002 1998 0.1234
1002 1999 0.0956
1003 1997 0.1567
1003 1998 0.0923
1003 1999 0.1834
1004 1997 0.2890
1004 1998 0.2102
1004 1999 0.2654
1005 1997 0.0421
1005 1998 0.0645
1005 1999 0.0389
1006 1997 0.1945
1006 1998 0.1612
1006 1999 0.1789
1007 1997 0.3456
1007 1998 0.2987
1007 1999 0.3201
1008 1997 0.0198
1008 1998 0.0312
1008 1999 0.0156
1009 1997 0.1123
1009 1998 0.1389
1009 1999 0.1456
1010 1997 0.2567
1010 1998 0.1998
1010 1999 0.2234
;
run;

/* Mock monthly returns (replaces monthlyreturn from LIBNAME) */
data monthret;
input CRSP_FUNDNO year CALDT YYMMDD8. mret month;
format CALDT YYMMDD8.;
datalines;
1001 1998 19980131 0.0187 1
1001 1998 19980228 0.0145 2
1001 1998 19980331 0.0210 3
1001 1998 19980430 0.0167 4
1001 1998 19980531 0.0234 5
1001 1998 19980630 0.0089 6
1002 1998 19980131 0.0123 1
1002 1998 19980228 0.0098 2
1002 1998 19980331 0.0145 3
1002 1998 19980430 0.0112 4
1002 1998 19980531 0.0167 5
1002 1998 19980630 0.0056 6
1003 1998 19980131 0.0145 1
1003 1998 19980228 0.0112 2
1003 1998 19980331 0.0178 3
1003 1998 19980430 0.0134 4
1003 1998 19980531 0.0201 5
1003 1998 19980630 0.0078 6
1004 1998 19980131 0.0234 1
1004 1998 19980228 0.0189 2
1004 1998 19980331 0.0267 3
1004 1998 19980430 0.0212 4
1004 1998 19980531 0.0289 5
1004 1998 19980630 0.0123 6
1005 1998 19980131 0.0056 1
1005 1998 19980228 0.0034 2
1005 1998 19980331 0.0067 3
1005 1998 19980430 0.0045 4
1005 1998 19980531 0.0078 5
1005 1998 19980630 0.0023 6
1006 1998 19980131 0.0167 1
1006 1998 19980228 0.0134 2
1006 1998 19980331 0.0189 3
1006 1998 19980430 0.0156 4
1006 1998 19980531 0.0212 5
1006 1998 19980630 0.0089 6
1007 1998 19980131 0.0289 1
1007 1998 19980228 0.0234 2
1007 1998 19980331 0.0312 3
1007 1998 19980430 0.0256 4
1007 1998 19980531 0.0334 5
1007 1998 19980630 0.0167 6
1008 1998 19980131 0.0023 1
1008 1998 19980228 0.0012 2
1008 1998 19980331 0.0034 3
1008 1998 19980430 0.0023 4
1008 1998 19980531 0.0045 5
1008 1998 19980630 0.0012 6
1009 1998 19980131 0.0112 1
1009 1998 19980228 0.0089 2
1009 1998 19980331 0.0134 3
1009 1998 19980430 0.0101 4
1009 1998 19980531 0.0156 5
1009 1998 19980630 0.0067 6
1010 1998 19980131 0.0212 1
1010 1998 19980228 0.0167 2
1010 1998 19980331 0.0245 3
1010 1998 19980430 0.0198 4
1010 1998 19980531 0.0267 5
1010 1998 19980630 0.0112 6
;
run;

/* Mock Fama-French + Carhart 4 factors (replaces data.factors_monthly) */
data ff;
input year month mktrf smb hml umd rf;
datalines;
1998 1  0.0123  0.0045 -0.0023  0.0067 0.0042
1998 2  0.0189  0.0078 -0.0034  0.0112 0.0041
1998 3  0.0256  0.0034 -0.0012  0.0145 0.0043
1998 4  0.0098  0.0056 -0.0045  0.0089 0.0042
1998 5  0.0167  0.0023 -0.0067  0.0134 0.0044
1998 6  0.0034  0.0012 -0.0078  0.0045 0.0043
;
run;

/* Mock CRSP value-weighted index (replaces data.crspvw) */
data vw;
input year month vwretx;
datalines;
1998 1 0.0145
1998 2 0.0212
1998 3 0.0278
1998 4 0.0112
1998 5 0.0189
1998 6 0.0056
;
run;

/* ---- Replicate Table 3 logic from Carhart4FactorModel.sas ---- */

/* Calculate rank according to previous year's return */
proc sort data=annret;
by year;
run;

proc rank data=annret out=retrank groups=10;
by year;
var annret;
ranks aretrank;
run;

data retrank;
set retrank;
year=year+1;
prank=aretrank;
keep crsp_fundno year annret prank;
proc sort; by crsp_fundno year;
run;

/* Calculate monthly portfolio return by decile */
data mret1;
merge monthret(in=in1) retrank(in=in2);
by crsp_fundno year;
if in1 and in2;
proc sort; by year month prank;
run;

proc means data=mret1 noprint;
by year month prank;
var mret;
output out=portret1(drop=_type_) mean=portret;
run;

/* Prepare dataset for Carhart 4-factor regression */
data reg_10;
merge portret1(in=in1) vw(in=in2) ff(in=in3);
by year month;
if in1 and in2 and in3;
vwrf=vwretx-rf;
proc sort; by prank;
run;

/* CAPM regression by decile */
proc reg data=reg_10 outest=capm tableout noprint;
by prank;
model portret=vwrf /adjrsq;
run;

/* Carhart Four-Factor regression by decile */
proc reg data=reg_10 outest=ff4 tableout noprint;
by prank;
model portret=mktrf smb hml umd /adjrsq;
run;

/* Print CAPM results */
proc print data=capm noobs;
title "CAPM Regression Estimates by Return Decile";
run;

/* Print Carhart Four-Factor results */
proc print data=ff4 noobs;
title "Carhart Four-Factor Model Estimates by Return Decile";
run;

/* Summary statistics for portfolio returns */
proc means data=reg_10 noprint;
by prank;
var portret;
output out=stat10 mean=portret_avg std=portret_std;
run;

proc print data=stat10 noobs;
title "Portfolio Return Statistics by Decile";
run;
