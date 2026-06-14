/* Two-factor ANOVA on the expansion ratio (ER), from 47.sas: the
   %analyze macro fits   model &var = Size Feed Size*Feed / ss3 solution
   for each response and follows up with Tukey-adjusted LSMeans on the
   Size main effect and the Size*Feed cells. Shown here for ER. */

title "ANOVA for ER";

proc glm data=extrusion;
    class Size Feed;

    model ER = Size Feed Size*Feed / ss3 solution;

    lsmeans Size / adjust=tukey lines cl;

    lsmeans Size*Feed /slice=Size pdiff;
    lsmeans Size*Feed /slice=Feed pdiff;

    lsmeans Size*Feed / pdiff adjust=tukey cl;
run;
quit;
