/* Derived from geethamalika/GFORMULA-SAS example1_intvisittype_comp.sas */
/* This example demonstrates the "visit-type" intervention      */
/* pattern where measurement only occurs at certain time points */
/* and the treatment carries forward between visits.            */
/*                                                              */
/*   data sample;                                               */
/*   set sample;                                                */
/*   if time = 1 or time = 3 then act = act_l1;                 */
/*   run;                                                       */
/*                                                              */
/* This represents the "no clinical visit at time 1 and time 3" */
/* case where we observe the carried-forward exercise level     */
/* from the previous time point.                                */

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

/* Save 'before' for comparison */
data sample_before;
    set sample(keep = id time act act_l1) ;
run;

/* Carry-forward intervention: at time 1 and time 3 we don't observe */
/* a fresh measurement, so act is set to act_l1.                     */
data sample;
set sample;
if time = 1 or time = 3 then act = act_l1 ;
run;

proc means data=sample n nmiss mean min max ;
title 'After carry-forward: act has no missing, has lower variance';
class time ;
var act act_l1 ;
run;

proc compare base=sample_before compare=sample(keep=id time act act_l1) listobs maxprint=10 ;
id id time ;
title 'Rows where act changed by the carry-forward step';
run;
