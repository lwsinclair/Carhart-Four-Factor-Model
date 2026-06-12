/* Carhart Four-Factor Model - Fund Summary Statistics (Table 1 replication)
   Source: Carhart4FactorModel.sas - fund summary, flows, loads, and age
   Mock data substituted for LIBNAME data.* external datasets */

/* Inline mock data replacing data.fundsummary */
data fundsummary;
input CRSP_FUNDNO CRSP_OBJ_CD $ CALDT YYMMDD8. TNA_LATEST EXP_RATIO TURN_RATIO first_offer_dt YYMMDD8.;
format CALDT YYMMDD8. first_offer_dt YYMMDD8.;
datalines;
1001 EDYG 19981231 450.5 0.0125 0.85 19920101
1001 EDYG 19991231 480.2 0.0132 0.92 19920101
1001 EDYG 20001231 410.8 0.0140 0.78 19920101
1002 EDYB 19981231 620.3 0.0110 0.65 19880601
1002 EDYB 19991231 645.0 0.0115 0.70 19880601
1002 EDYB 20001231 590.1 0.0118 0.68 19880601
1003 EDYI 19981231 280.0 0.0095 0.45 19950301
1003 EDYI 19991231 295.5 0.0098 0.48 19950301
1003 EDYI 20001231 310.0 0.0100 0.44 19950301
1004 EDYG 19981231 520.0 0.0130 0.90 19910501
1004 EDYG 19991231 540.5 0.0135 0.88 19910501
1004 EDYG 20001231 560.3 0.0142 0.82 19910501
1005 EDYB 19981231 350.0 0.0120 0.60 19930701
1005 EDYB 19991231 365.0 0.0125 0.62 19930701
1005 EDYB 20001231 378.0 0.0128 0.58 19930701
;
run;

/* Inline mock monthly returns - cover 1998 fully (12 months, 2 funds) for annual aggregation */
data monthlyreturn;
input CRSP_FUNDNO CALDT YYMMDD8. MRET;
format CALDT YYMMDD8.;
datalines;
1001 19980131 0.045
1001 19980228 0.032
1001 19980331 0.018
1001 19980430 0.025
1001 19980531 0.038
1001 19980630 0.012
1001 19980731 0.055
1001 19980831 0.022
1001 19980930 0.042
1001 19981031 0.016
1001 19981130 0.029
1001 19981231 0.051
1001 19990131 0.038
1001 19990228 0.025
1001 19990331 0.014
1001 19990430 0.019
1001 19990531 0.031
1001 19990630 0.008
1001 19990731 0.042
1001 19990831 0.018
1001 19990930 0.036
1001 19991031 0.012
1001 19991130 0.022
1001 19991231 0.044
1002 19980131 0.028
1002 19980228 0.021
1002 19980331 0.015
1002 19980430 0.018
1002 19980531 0.024
1002 19980630 0.009
1002 19980731 0.035
1002 19980831 0.014
1002 19980930 0.029
1002 19981031 0.011
1002 19981130 0.019
1002 19981231 0.033
1002 19990131 0.025
1002 19990228 0.018
1002 19990331 0.011
1002 19990430 0.014
1002 19990531 0.020
1002 19990630 0.007
1002 19990731 0.031
1002 19990831 0.013
1002 19990930 0.024
1002 19991031 0.009
1002 19991130 0.016
1002 19991231 0.028
;
run;

/* Inline mock data replacing data.rearload */
data rearload;
input CRSP_FUNDNO BEGDT YYMMDD8. rear_load;
format BEGDT YYMMDD8.;
datalines;
1001 19920101 0.005
1002 19880601 0.000
1003 19950301 0.000
1004 19910501 0.005
1005 19930701 0.000
;
run;

/* Inline mock data replacing data.frontload */
data frontload;
input CRSP_FUNDNO BEGDT YYMMDD8. front_load;
format BEGDT YYMMDD8.;
datalines;
1001 19920101 0.0350
1002 19880601 0.0000
1003 19950301 0.0175
1004 19910501 0.0350
1005 19930701 0.0000
;
run;

/* ---- Replicate Table 1 logic from Carhart4FactorModel.sas ---- */

data fundsum;
set fundsummary;
if CRSP_OBJ_CD in ("EDYG","EDYB","EDYI");
year=year(CALDT);
proc sort; by crsp_fundno year;
run;

data fundno;
set fundsum;
keep crsp_fundno;
proc sort; by crsp_fundno;
run;

data monthret;
set monthlyreturn;
year=year(caldt);
mret=log(1+mret);
if mret ne .;
proc sort; by crsp_fundno year;
run;

proc means data=monthret noprint;
by crsp_fundno year;
var mret;
output out=annret(drop=_type_) sum=annret;
run;

data annret;
set annret;
if _freq_=12;
annret=exp(annret)-1;
run;

data fundsum;
merge fundsum(in=in1) annret(in=in2);
by crsp_fundno year;
if in1 and in2;
run;

/* calculate total fund amount */
proc sql;
   create table fund_count as
     select count(distinct(CRSP_FUNDNO)) as fundno from fundsum;
quit;

/* calculate average fund amount, average TNA and average Expense Ratio */
proc sql;
   create table summary as
     select year,count(distinct(CRSP_FUNDNO)) as fundno,
            mean(TNA_LATEST) as tna_mean, mean(EXP_RATIO) as exp_mean
     from fundsum group by year;
quit;

proc means data=summary noprint;
var fundno tna_mean exp_mean;
output out=avg_count_tna_exp(drop=_type_) mean=avg_count avg_tna avg_exp;
run;

/* calculate flow & Mturn */
data fundsum1;
set fundsum;
year=year+1;
ptna=TNA_LATEST;
keep year CRSP_FUNDNO ptna annret;
proc sort; by CRSP_FUNDNO year;
run;

data for_flow;
merge fundsum(in=in1) fundsum1(in=in2);
by CRSP_FUNDNO year;
if in1 and in2;
keep CRSP_FUNDNO year TNA_LATEST ptna annret TURN_RATIO;
run;

data for_flow;
set for_flow;
flow=(TNA_LATEST-ptna*(1+annret))/ptna;
Mturn=TURN_RATIO+0.5*flow;
run;

proc sql;
   create table flow_cros_avg as
     select year,mean(flow) as flow_mean, mean(Mturn) as Mturn_mean
     from for_flow group by year;
quit;

proc means data=flow_cros_avg noprint;
var flow_mean Mturn_mean;
output out=avg_flow_Mturn(drop=_type_) mean=avg_flow avg_Mturn;
run;

/* load calculation */
data rearloadfilt;
set rearload;
if rear_load^=-99;
year=year(BEGDT);
if rear_load=. then rear_load=0;
keep crsp_fundno year rear_load;
proc sort; by crsp_fundno year;
run;

data frontloadfilt;
set frontload;
if front_load^=-99;
year=year(BEGDT);
if front_load=. then front_load=0;
keep crsp_fundno year front_load;
proc sort; by crsp_fundno year;
run;

proc means data=rearloadfilt noprint;
by crsp_fundno year;
var rear_load;
output out=rear sum=rear_ann;
run;

proc means data=frontloadfilt noprint;
by crsp_fundno year;
var front_load;
output out=front sum=front_ann;
run;

data load;
merge rear front;
by crsp_fundno year;
if rear_ann=. then rear_ann=0;
if front_ann=. then front_ann=0;
load=rear_ann+front_ann;
run;

data load;
merge fundno(in=in1) load;
by crsp_fundno;
if in1;
run;

proc means data=load noprint;
by crsp_fundno;
var load;
output out=totalload sum=load_sum;
run;

data withload;
set totalload;
if load_sum^=0;
run;

proc sql;
    create table load_count as
     select count(CRSP_FUNDNO) as load_count from withload;
    create table load_pct as
     select fundno,load_count from fund_count, load_count;
quit;

data load_pct;
set load_pct;
load_pct=load_count/fundno;
run;

/* Print summary of Table 1 statistics */
proc print data=avg_count_tna_exp noobs;
title "Table 1: Average Fund Count, TNA, and Expense Ratio";
run;

proc print data=avg_flow_Mturn noobs;
title "Table 1: Average Flow and Turnover";
run;

proc print data=load_pct noobs;
title "Table 1: Fund Load Statistics";
run;
