/*************************************************************************/
/* HIM 6464C Final Project                                               */
/* Evidence-Based Quality Improvement Analytics Project                  */
/*************************************************************************/

/* Name(s): */
/* Group #: */
/* GitHub URL: */
/* Research Question: */

/*************************************************************************/
/* LIBNAME STATEMENT                                                     */
/*************************************************************************/

libname final "/your/path";

/*************************************************************************/
/* ODS HTML SETUP                                                       */
/*************************************************************************/

ods html path="..."
file="Final_Project.html"
style=htmlblue;

title;
footnote;

/*************************************************************************/
/* PART 1: RESEARCH QUESTION                                         */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] Research Question}

INSERT RESEARCH QUESTION HERE

Hypothesis:
INSERT HYPOTHESIS HERE
";

/*************************************************************************/
/* PART 2: ANALYSIS	                                                     */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] Methods}

Data Preparation and Formats";




/*************************************************************************/
/* TABLE 1: DESCRIPTIVE ANALYSIS                                        */
/*************************************************************************/

title1 "Table 1. Study Population Characteristics";

proc freq data=final.bc_data;
tables ...
;
run;

/*************************************************************************/
/* GRAPH 1                                                              */
/*************************************************************************/

title1 "Figure 1";

proc sgplot data=final.bc_data;
...
run;

/*************************************************************************/
/* GRAPH 2                                                              */
/*************************************************************************/

title1 "Figure 2";

proc sgplot data=final.bc_data;
...
run;

/*************************************************************************/
/* CRUDE LOGISTIC REGRESSION                                            */
/*************************************************************************/

title1 "Crude Logistic Regression";

proc logistic data=final.bc_data descending;
...
run;

/*************************************************************************/
/* ADJUSTED LOGISTIC REGRESSION                                         */
/*************************************************************************/

title1 "Adjusted Logistic Regression";

proc logistic data=final.bc_data descending;
...
run;


/*************************************************************************/
/* PART 3: EHR DATA VALIDITY                                         */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] EHR Data Validity Assessment}

Write here
";

/*************************************************************************/
/* PART 4: EXECUTIVE RECOMMENDATION                                  */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] Executive Recommendation}

Include:

* Summary of findings
* Recommended interventions
* Data infrastructure recommendations
* Metrics to monitor
* Final recommendation
";

/*************************************************************************/
/* PART 5: AI EVALUATION			                                     */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] Executive Recommendation}

Discuss the following 1-2 paragraphs:
•	Why that AI platform was selected instead of the others
•	What the AI did well
•	What information was missing
•	What information required verification
•	Any potential inaccuracies
•	Whether the output was appropriate for the audience

";
/*************************************************************************/
/* CLOSE ODS                                                            */
/*************************************************************************/

ods html close;
