/* Derived from geethamalika/GFORMULA-SAS example_censor.sas */
/* The lag/lag2 + first.id pre-processing step that produces  */
/* the time-varying confounder lags. This is a canonical      */
/* g-formula data-prep pattern: shift treatment and confounder*/
/* one and two periods back, with explicit handling for the   */
/* very first observation per subject (no prior history).     */
/* Uses a 200-row slice of the real surv4_MAR_D.csv data from */
/* the repo.                                                  */

proc import datafile="input/surv4_MAR_D.csv"
        out=want
        dbms=csv
        replace;
     getnames=yes;
run;


data want1; set want;
by id;
A_l1=lag(A);
L_l1=lag(L);
A_l2 = lag2(A);
L_l2 = lag2(L);
if first.id = 1 then do;
	a_l1 = A ;
	a_l2 = A ;
	l_l1 = 0 ;
	l_l2 = 0 ;
end;
if t0 = 1 then do ;
	a_l2 = a_l1 ;
	l_l2 = 0 ;
end;
run;

proc means data=want1 n mean min max ;
title 'Lagged A and L values';
var t0 A L A_l1 L_l1 A_l2 L_l2 ;
run;

proc print data=want1(obs=15) noobs ;
title 'First 15 rows of lagged dataset';
var id t0 A A_l1 A_l2 L L_l1 L_l2 ;
run;
