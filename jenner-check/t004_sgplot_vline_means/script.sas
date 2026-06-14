/* Mean-response interaction plot from the %analyze macro in 47.sas:
       proc sgplot data=extrusion;
           styleattrs wallcolor=white;
           vline Size / response=&var stat=mean group=Feed markers;
       run;
   Shown here for the ER response. */

title "Mean ER by Size, grouped by Feed";

proc sgplot data=extrusion;
    styleattrs wallcolor=white;
    vline Size / response=ER stat=mean group=Feed markers;
run;
