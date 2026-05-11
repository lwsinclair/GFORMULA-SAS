/* Derived from geethamalika/GFORMULA-SAS example1.sas */
/* The censoring transformation data step. The pattern is:    */
/*   - If censlost=1, set both dia and dead to missing        */
/*     (subject was censored, so we observe neither)          */
/*   - Else if dead=1, set dia to missing                     */
/*     (death is a competing event preventing dia observation)*/
/* This is the canonical pattern for handling competing risks */
/* + loss to follow-up in g-formula analyses. We exercise     */
/* example1.sas's full %create_sample data generator, then    */
/* the censoring transformation, then summarise the result    */
/* with PROC FREQ and PROC MEANS on the missingness pattern.  */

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

/* THE censoring transformation — lifted verbatim from example1.sas */
data sample;
set sample;
if censlost=1 then do;
       dia= .;
       dead= .;
end;
else do;
   if dead=1 then dia= .;
end;
run;

/* Quick summary of what the transformation produced */
proc means data=sample n nmiss mean min max ;
title 'Missingness in DIA and DEAD after censoring transformation';
var dia dead censlost ;
run;

proc freq data=sample ;
title 'DIA outcome distribution after censoring';
tables censlost*dia / nocum nopercent norow nocol missing ;
run;
