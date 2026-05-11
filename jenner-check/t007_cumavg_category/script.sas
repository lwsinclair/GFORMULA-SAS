/* Derived from geethamalika/GFORMULA-SAS example1cumavgcat.sas */
/* This example uses cov2ptype = lag1cumavgcat with                */
/*     cov2knots = 1 20 40 60 : 3 25 45 65                         */
/* The colon separates two sets of category knots used for         */
/* categorising the cumulative average activity level at lags 1    */
/* and 2. Internally the macro bins act into discrete categories   */
/* before fitting models — we reproduce that binning step here     */
/* against example1's full sample data, then summarise the bin     */
/* membership.                                                     */

%macro create_sample ;
%let condition = ;
%let condition = dia or censlost or dead ;

    data sample(drop = i j ahbp1-ahbp8 aact1-aact8);

        call streaminit(5027);

        do i=1 to 1000;
            baseage = int( 35 + 25*rand('uniform'));

            array ahbp(8);
            array aact(8);

            do j=1 to 8;
                ahbp(j) = (0.2>rand('uniform'));
                if j > 1 & ahbp(j-1) = 1 then ahbp(j) = 1 ;

                aact(j)=(0.7>rand('uniform'));
                if aact(j)=1 then do;
                    aact(j) = int(exp(3.5+0.4*(rand('normal'))));
                end;
            end;

            do j=3 to 8  until ( &condition   ) ;
                id=i;
                time=j-3;

                hbp     = ahbp(j);
                hbp_l1  = ahbp(j-1);
                hbp_l2  = ahbp(j-2);

                act     = aact(j);
                act_l1  = aact(j-1);
                act_l2  = aact(j-2);

                dia = ( (j/500) >rand('uniform'));
                censlost  = (0.05>rand('uniform'));
                dead      = (0.05>rand('uniform'));

                output;

            end;
        end;
    run;
%mend ;

%create_sample;

/* Reproduce the categorisation step from cov2ptype=lag1cumavgcat */
/* using the cov2knots = 1 20 40 60 : 3 25 45 65 specification.   */
/* The first set (1 20 40 60) bins the lag-1 cumulative average; */
/* the second set (3 25 45 65) bins the lag-2 cumulative average. */

data cumavg_binned ;
    set sample ;
    /* Knots set A applied to act_l1 (lag-1) */
    if      act_l1 < 1   then act_l1_cat = 0 ;
    else if act_l1 < 20  then act_l1_cat = 1 ;
    else if act_l1 < 40  then act_l1_cat = 2 ;
    else if act_l1 < 60  then act_l1_cat = 3 ;
    else                       act_l1_cat = 4 ;

    /* Knots set B applied to act_l2 (lag-2) */
    if      act_l2 < 3   then act_l2_cat = 0 ;
    else if act_l2 < 25  then act_l2_cat = 1 ;
    else if act_l2 < 45  then act_l2_cat = 2 ;
    else if act_l2 < 65  then act_l2_cat = 3 ;
    else                       act_l2_cat = 4 ;
run ;

proc freq data=cumavg_binned ;
title 'Distribution across the lag-1 cumulative average bins (knots: 1 20 40 60)';
tables act_l1_cat / nocum ;
run ;

proc freq data=cumavg_binned ;
title 'Distribution across the lag-2 cumulative average bins (knots: 3 25 45 65)';
tables act_l2_cat / nocum ;
run ;

proc means data=cumavg_binned n mean std min max ;
title 'Numerical summary of binned activity levels';
class act_l1_cat ;
var act_l1 ;
run ;
