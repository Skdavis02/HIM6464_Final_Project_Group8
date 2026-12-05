/*************************************************************************/
/* HIM 6464C Final Project                                               */
/* Evidence-Based Quality Improvement Analytics Project                  */
/*************************************************************************/

/* Name(s): Sydni Davis, Julia Parys, & Ketwana Smith */

/* Group #: 8 */

/* GitHub URL:
   https://github.com/Skdavis02/HIM6464_Final_Project_Group8
*/

/* Research Question:
   Among patients eligible for breast cancer screening,
   are those with prior breast imaging completed outside
   the health system less likely to be documented as
   up-to-date on breast cancer screening after adjusting
   for age, insurance type, rurality, annual wellness visit
   completion, and no-show history?
*/

/*************************************************************************/
/* LIBNAME STATEMENT                                                     */
/*************************************************************************/

libname final "/home/u64291420";

/*************************************************************************/
/* ODS HTML SETUP                                                        */
/*************************************************************************/

ods html
   path="/home/u64291420"
   file="Final_Project.html"
   style=htmlblue;

title;
footnote;


/*************************************************************************/
/* PART 1: RESEARCH QUESTION                                             */
/*************************************************************************/

ods text='^{style [fontweight=bold fontsize=14pt]
Research Question
}';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=12pt]
Research Question
}';

ods text='Among patients eligible for breast cancer screening, are those with prior breast imaging completed outside the health system less likely to be documented as up-to-date on breast cancer screening after adjusting for age, insurance type, rurality, annual wellness visit completion, and no-show history?';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=12pt]
Hypothesis
}';

ods text='Patients with prior breast imaging completed outside the health system will have lower odds of being documented as up-to-date on breast cancer screening compared with patients without prior outside-system imaging after adjusting for age, insurance type, rurality, annual wellness visit completion, and no-show history.';

ods text=' ';


/*************************************************************************/
/* PART 2: ANALYSIS                                                      */
/*************************************************************************/

ods text=' ';

ods text='^{style [fontweight=bold fontsize=14pt]
Methods
}';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=12pt]
Data Preparation and Formats
}';

ods text='Data were reviewed using PROC CONTENTS and PROC FREQ to verify variable coding, completeness, and distribution characteristics.';

ods text='Variable labels were applied to improve readability, and a custom format was created for No_Show_History to provide descriptive reporting categories.';

ods text=' ';

/* Review Dataset Structure */

proc contents data=final.bc;
run;

/* Review Variable Distributions */

proc freq data=final.bc;

   tables
      Up_To_Date_Screening
      Prior_Imaging_Outside_System
      Insurance
      Rural_Urban
      Annual_Wellness_Visit
      No_Show_History
      / missing;

run;

/* Create Formats */

proc format;

   value noshowfmt
      0 = "0 Missed Appointments"
      1 = "1 Missed Appointment"
      2 = "2 Missed Appointments";

run;

/* Apply Labels and Formats */

data bc_data;

   set final.bc;

   label
      Patient_ID                    = "Patient Identifier"
      Age                           = "Patient Age (Years)"
      Race_Ethnicity                = "Race/Ethnicity"
      Insurance                     = "Primary Insurance Type"
      Rural_Urban                   = "Residence Classification"
      Clinic_ID                     = "Clinic Identifier"
      Annual_Wellness_Visit         = "Annual Wellness Visit Completed"
      No_Show_History               = "Number of Missed Appointments"
      PCP_Assigned                  = "Primary Care Provider Assigned"
      Reminder_Sent                 = "Screening Reminder Sent"
      Up_To_Date_Screening          = "Up-to-Date on Breast Cancer Screening"
      Prior_Imaging_Outside_System  = "Prior Imaging Completed Outside Health System"
      Prior_Imaging_Available       = "Prior Imaging Available to Clinicians"
      Callback_Required             = "Callback Required After Screening"
      Additional_Imaging            = "Additional Imaging Performed"
      Biopsy_Recommended            = "Biopsy Recommended"
      Follow_Up_Completed           = "Follow-Up Completed"
      HIE_Connected                 = "Health Information Exchange Connected"
      Imaging_Record_Complete       = "Imaging Record Complete"
      EHR_Data_Validated            = "Electronic Health Record Data Validated"
      Missed_Screening_Opportunity  = "Missed Screening Opportunity"
      Potential_Data_Quality_Issue  = "Potential Data Quality Issue";

   format No_Show_History noshowfmt.;

run;


/*************************************************************************/
/* TABLE 1: DESCRIPTIVE ANALYSIS                                         */
/*************************************************************************/

title;

ods text='^{style [fontweight=bold fontsize=12pt]
Table 1. Study Population Characteristics
}';

ods text=' ';

ods text='Table 1 summarizes the demographic and healthcare utilization characteristics of patients included in the breast cancer screening analysis.';

/* Age Summary */

proc means data=bc_data n mean std min max;

   var Age;

run;

/* Categorical Variables */

proc freq data=bc_data;

   tables
      Race_Ethnicity
      Insurance
      Rural_Urban
      Annual_Wellness_Visit
      No_Show_History
      PCP_Assigned
      Reminder_Sent
      Up_To_Date_Screening
      Prior_Imaging_Outside_System
      / nocum;

run;

/* Narrative Interpretation */

ods text=' ';

ods text='The study population included 500 patients eligible for breast cancer screening. Patient demographic, insurance, geographic, and healthcare utilization characteristics are summarized above. The descriptive analysis provides context for evaluating factors associated with breast cancer screening compliance, including prior imaging completed outside the health system.';

data Table1_StudyPopulation;

   set bc_data;

   keep
      Age
      Race_Ethnicity
      Insurance
      Rural_Urban
      Annual_Wellness_Visit
      No_Show_History
      Up_To_Date_Screening
      Prior_Imaging_Outside_System;

run;

proc export
   data=Table1_StudyPopulation
   outfile="/home/u64291420/Table1_StudyPopulation.csv"
   dbms=csv
   replace;

run;


/*************************************************************************/
/* TABLE 2: RESEARCH QUESTION ANALYSIS                                   */
/*************************************************************************/

title1
   "Table 2. Association Between Prior Imaging Outside the Health System and Screening Status";

proc freq data=bc_data;

   tables
      Prior_Imaging_Outside_System *
      Up_To_Date_Screening
      / chisq;

run;

ods text="
Table 2 presents the relationship between prior imaging completed outside the health system and up-to-date breast cancer screening status. The chi-square test did not identify a statistically significant association between prior outside-system imaging and documented screening status (p=0.5046).
";

/*************************************************************************/
/* GRAPH 1: SCREENING STATUS BY PRIOR OUTSIDE IMAGING                    */
/*************************************************************************/

title1
   "Figure 1. Breast Cancer Screening Status by Prior Imaging Outside the Health System";

proc sgplot data=bc_data;

   vbar Prior_Imaging_Outside_System /
      group=Up_To_Date_Screening
      groupdisplay=cluster
      datalabel;

   xaxis label="Prior Imaging Outside Health System";
   yaxis label="Number of Patients";

run;


ods text="
Figure 1 displays the distribution of breast cancer
screening status among patients with and without prior
imaging completed outside the health system. This figure
provides an initial visual assessment of the relationship
between external imaging history and documented screening
compliance.
";

proc freq data=bc_data noprint;

   tables
      Prior_Imaging_Outside_System *
      Up_To_Date_Screening
      / out=Table2_ResearchQuestion;

run;

proc export
   data=Table2_ResearchQuestion
   outfile="/home/u64291420/Table2_ResearchQuestion.csv"
   dbms=csv
   replace;
run;


/*************************************************************************/
/* GRAPH 2: BREAST CANCER SCREENING STATUS BY ANNUAL WELLNESS VISIT      */
/*************************************************************************/

title1
   "Figure 2. Breast Cancer Screening Status by Annual Wellness Visit Completion";

proc sgplot data=bc_data;

   vbar Annual_Wellness_Visit /
      group=Up_To_Date_Screening
      groupdisplay=cluster
      datalabel;

   xaxis label="Annual Wellness Visit Completion";
   yaxis label="Number of Patients";

run;

ods text="
Figure 2 displays breast cancer screening status among
patients who did and did not complete an annual wellness
visit during the measurement period. Completion of an
annual wellness visit may influence preventive care
utilization, including adherence to recommended breast
cancer screening guidelines.
";


/*************************************************************************/
/* CRUDE LOGISTIC REGRESSION                                             */
/*************************************************************************/

title1 "Crude Logistic Regression";

proc logistic data=bc_data descending;

   class
      Prior_Imaging_Outside_System (ref='No')
      / param=ref;

   model Up_To_Date_Screening =
      Prior_Imaging_Outside_System;

run;

ods text="
The crude logistic regression model examined the
association between prior breast imaging completed
outside the health system and up-to-date breast cancer
screening status. Patients with prior outside-system
imaging had lower odds of being documented as up-to-date
on breast cancer screening compared with patients
without prior outside-system imaging (OR=0.853,
95% CI: 0.534-1.362). However, this association was
not statistically significant (p=0.5049), suggesting
that prior outside-system imaging alone was not
associated with screening documentation status in the
unadjusted model.
";


/*************************************************************************/
/* ADJUSTED LOGISTIC REGRESSION                                          */
/*************************************************************************/

title1 "Adjusted Logistic Regression";

proc logistic data=bc_data descending;

   class
      Prior_Imaging_Outside_System (ref='No')
      Insurance                    (ref='Commercial')
      Rural_Urban                  (ref='Urban')
      Annual_Wellness_Visit        (ref='No')
      / param=ref;

   model Up_To_Date_Screening =
      Prior_Imaging_Outside_System
      Age
      Insurance
      Rural_Urban
      Annual_Wellness_Visit
      No_Show_History;

run;

ods text="
The adjusted logistic regression model examined the
association between prior imaging completed outside the
health system and up-to-date breast cancer screening
status after controlling for age, insurance type,
rurality, annual wellness visit completion, and no-show
history. Prior imaging completed outside the health
system was not significantly associated with screening
status (OR=0.842, 95% CI: 0.519-1.365, p=0.4852).

Several adjustment variables demonstrated significant
associations with screening status. Patients who
completed an annual wellness visit had greater odds of
being up-to-date on breast cancer screening (OR=1.568,
95% CI: 1.008-2.441, p=0.0461).

Rurality (OR=0.607,
95% CI: 0.393-0.937, p=0.0240) and no-show history
(OR=0.740, 95% CI: 0.565-0.969, p=0.0288) were also
significantly associated with screening compliance.
";

ods text=' ';


/*************************************************************************/
/* RESULTS SUMMARY                                                       */
/*************************************************************************/

ods text=' ';

ods text='^{style [fontweight=bold fontsize=12pt]
Results Summary
}';

ods text='The primary analysis did not identify a statistically significant association between prior imaging completed outside the health system and documented breast cancer screening status. However, annual wellness visit completion, rurality, and no-show history were significantly associated with screening compliance and may represent important targets for quality improvement interventions.';

ods text=' ';

/*************************************************************************/
/* PART 3: EHR DATA VALIDITY                                             */
/*************************************************************************/

ods text=' ';

ods text = "
^{style [fontweight=bold fontsize=14pt] EHR Data Validity Assessment}
";

ods text=' ';

ods text = "
In evaluating this dataset, administrative variables generated within a clinic's own scheduling and billing systems, such as age, insurance type, annual wellness visit completion, and missed appointment history, are highly likely to be captured accurately. However, variables that depend on patient self-reporting or fragmented health information networks, specifically whether a patient had prior imaging outside the system or completed follow-up care, are prone to being incomplete or inconsistently documented.

Furthermore, we must consider that EHR data can sometimes be inaccurate due to system flaws. For example, a Harvard case study highlighted how an EHR automation error defaulted an interrupted, unfinalized mammogram report to normal, which sent the wrong result to the patient and delayed a breast cancer diagnosis by 18 months. This kind of automated error, combined with missing clinical context such as breast density, imaging scores, and travel distance to facilities, introduces bias into the data. Missing information can underestimate breast cancer screening rates because patients receiving mammograms at outside facilities are not always credited in the health system's records.

Missing prior mammogram reports from outside the health system can also negatively impact patient safety and healthcare costs. Without previous baseline images for comparison, radiologists may order additional imaging studies, increasing callback rates and potentially exposing patients to unnecessary testing and financial burden. Additionally, as demonstrated in the Harvard case study, failures in EHR documentation and communication can delay diagnosis and treatment.

Although the adjusted logistic regression model found that prior imaging completed outside the health system was not a statistically significant predictor of screening status, gaps in external imaging data and potential EHR documentation errors may affect the validity of these findings. Overall, because outside imaging may not be consistently captured, coordinated across organizations, or verified within the EHR, the validity of the dataset and resulting quality measures may be compromised.
";

ods text = " ";

ods text=' ';


/*************************************************************************/
/* PART 4: EXECUTIVE RECOMMENDATION                                      */
/*************************************************************************/

ods escapechar='^';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=14pt]
Executive Recommendation
}';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=12pt]
Summary of Findings
}';

ods text='The analysis examined whether patients who previously completed breast imaging outside the health system were less likely to be documented as up to date on breast cancer screening.';

ods text='Of the 500 patients included in the study, 76.4% were documented as up to date, while 23.6% were not.';

ods text='Although patients with prior outside-system imaging had slightly lower documented screening rates than those without outside-system imaging, the difference was not statistically significant. This finding remained consistent after adjusting for age, insurance type, rurality, annual wellness visit completion, and no-show history (Davis et al., 2026).';

ods text='While the findings did not statistically support the original hypothesis, the analysis identified three other factors that deserve the attention of healthcare leadership.';

ods text='Patients living in rural areas had significantly lower odds of being documented as up to date on breast cancer screening. Patients who completed an annual wellness visit had higher odds of being documented as up to date. Additionally, each missed appointment was associated with lower odds of being documented as up to date on breast cancer screening (Davis et al., 2026).';

ods text='These findings suggest that healthcare access, preventive care utilization, and patient engagement may play important roles in documented breast cancer screening compliance. Focusing improvement efforts on these areas could help the health system address screening gaps and improve preventive care among eligible patients.';

ods text=' ';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=12pt]
Recommended Interventions
}';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=12pt]
Improve Access to Breast Cancer Screening in Rural Communities
}';

ods text='The organization should consider partnering with local healthcare facilities and offering mobile mammography services in rural communities.';

ods text='Our analysis found that rural patients had significantly lower odds of being documented as up to date on breast cancer screening (Davis et al., 2026).';

ods text='Sprague et al. (2021) identified travel distance and limited access to healthcare services as barriers to breast cancer care in rural areas. Bringing screening services closer to patients could reduce transportation barriers, increase screening participation, and help address disparities between rural and urban populations.';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=12pt]
Incorporate Breast Cancer Screening into Annual Wellness Visits
}';

ods text='Patients who completed an annual wellness visit had 56.8% higher odds of being documented as up to date on breast cancer screening (Davis et al., 2026).';

ods text='The organization should use these visits as an opportunity to review screening history, educate patients, and schedule mammograms when needed.';

ods text='EHR reminders could also notify providers when patients are due for screening. The Centers for Disease Control and Prevention (CDC, 2026b) supports the use of provider reminders to increase screening participation.';

ods text='This approach could reduce missed opportunities for preventive care.';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=12pt]
Strengthen Patient Outreach and Follow-Up Processes
}';

ods text='Each missed appointment was associated with a 26% decrease in the odds of being documented as up to date on breast cancer screening (Davis et al., 2026).';

ods text='The organization should implement an EHR-based follow-up system that identifies patients with overdue screenings or missed appointments.';

ods text='Automated reminders, personal phone calls, and scheduling assistance could help patients overcome barriers to completing screenings.';

ods text='The CDC (2026a) identifies patient reminders as an effective strategy for increasing cancer screening participation.';

ods text='Assigning staff to monitor outstanding referrals and abnormal imaging results could also improve continuity of care and reduce the risk of delayed diagnoses.';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=12pt]
Conclusion
}';

ods text='The findings indicate that rurality, annual wellness visit completion, and no-show history are important factors associated with documented breast cancer screening status. Healthcare leadership should prioritize interventions that improve access to care, strengthen patient engagement, and support preventive screening efforts. Continued monitoring and evaluation of these initiatives will help ensure sustainable improvements in screening performance and data quality.';


/*************************************************************************/
/* PART 5: AI EVALUATION                                                 */
/*************************************************************************/

ods text=' ';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=14pt]
AI Evaluation
}';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=12pt]
Selection of AI Tool
}';

ods text='I selected ChatGPT to assist with developing the Executive Recommendation based on my experience comparing ChatGPT, Microsoft Copilot, and Claude earlier in the semester.';

ods text='Although all three platforms provided useful information, I felt that ChatGPT did the best job of organizing information, explaining key findings, and connecting related topics.';

ods text='For this project, ChatGPT helped organize our analytical findings, develop recommendations based on those findings, and present the information in a way that would be appropriate for the Chief Quality Officer and the organization''s Quality Improvement Committee.';

ods text='It also helped identify opportunities to strengthen the recommendations by connecting our findings to existing literature, EHR documentation practices, and patient safety concerns.';

ods text='Overall, the output was appropriate for the intended audience because it focused on the major findings and actionable recommendations rather than overwhelming leadership with technical or statistical information.';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=12pt]
Human Review and Verification
}';

ods text='Although ChatGPT was helpful throughout this process, the output still required human review and verification.';

ods text='One area that needed additional attention was the distinction between actual breast cancer screening completion and documented screening status within the EHR. This distinction is important because incomplete records do not necessarily mean that a patient has not completed screening.';

ods text='Statistical findings, interpretations, and references also required verification to ensure that the recommendations accurately reflected our analysis and the supporting literature.';

ods text='Another potential concern was that AI could overstate the relationship between variables or present an association as causation.';

ods text='Throughout the process, I reviewed and revised the AI-generated content to ensure that it aligned with our findings and the purpose of the project.';

ods text='This experience reinforced the importance of using generative AI as a supporting tool rather than a replacement for human judgment, critical thinking, and data validation.';

ods text=' ';



/*************************************************************************/
/* APPENDIX A: GENERATIVE AI PROMPTS AND OUTPUTS                         */
/*************************************************************************/

ods text=' ';

ods escapechar='^';

ods text='^{style [fontweight=bold fontsize=14pt]
Appendix A: Generative AI Prompts and Outputs
}';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=12pt]
Purpose of AI Use
}';

ods text='ChatGPT was used to assist with developing, organizing, and refining the Executive Recommendation. The following appendix documents four prompts submitted to ChatGPT and their corresponding AI-generated responses.';

ods text='Formatting note: Tables and headings have been formatted for Markdown, the visual dashboard has been transcribed into text, and interactive citations from the original response are not reproduced. References are retained as generated and have not been independently verified.';


/*************************************************************************/
/* PROMPT 1: INTERPRETATION OF ANALYTICAL FINDINGS                       */
/*************************************************************************/

ods text=' ';

ods text='^{style [fontweight=bold fontsize=12pt]
Prompt 1: Interpretation of Analytical Findings
}';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=11pt]
Original Prompt
}';

ods text='Interpret the breast cancer screening analysis and summarize the key findings.';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=11pt]
Original AI-Generated Response
}';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=11pt]
Interpretation of Breast Cancer Screening Analysis
}';

ods text='The analysis examined breast cancer screening performance among 500 eligible patients to determine whether prior breast imaging completed outside the health system was associated with a lower likelihood of being documented as up to date on breast cancer screening. Overall, 76.4% (382 patients) were documented as up to date, while 23.6% (118 patients) were not.';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=11pt]
Key Findings
}';

data work.ai_appendix_table1;

   length c1 c2 c3 $600;

   c1 = 'Prior outside-system imaging';
   c2 = 'No statistically significant association';
   c3 = 'The findings did not support the original hypothesis that patients with prior outside-system imaging were less likely to be documented as up to date.';
   output;

   c1 = 'Rural residence';
   c2 = '39.3% lower odds';
   c3 = 'Rural patients may face additional barriers to accessing preventive healthcare services.';
   output;

   c1 = 'Annual wellness visit completion';
   c2 = '56.8% higher odds';
   c3 = 'Annual wellness visits may provide opportunities to identify screening needs and coordinate preventive care.';
   output;

   c1 = 'Missed appointments';
   c2 = '26% lower odds per missed appointment';
   c3 = 'Missed appointments may indicate barriers to healthcare access, patient engagement, or continuity of care.';
   output;

run;

proc report
   data=work.ai_appendix_table1
   nowd
   style(report)=[width=100%];

   columns c1 c2 c3;

   define c1 / display 'Factor';
   define c2 / display 'Analytical Finding';
   define c3 / display 'Interpretation';

run;

ods text=' ';

ods text='^{style [fontweight=bold fontsize=11pt]
Implications for Healthcare Leadership
}';

ods text='Although the analysis did not statistically support the original hypothesis, the findings identified several opportunities for quality improvement. Healthcare leadership should consider prioritizing access to breast cancer screening in rural communities, incorporating screening assessments into annual wellness visits, and strengthening patient outreach and appointment follow-up processes.';

ods text='Potential interventions include mobile mammography services, partnerships with rural healthcare facilities, EHR-based screening reminders, and targeted outreach to patients with a history of missed appointments.';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=11pt]
Limitations of EHR-Derived Data
}';

ods text='An important limitation is that documented screening status may not accurately reflect actual screening completion. Patients may have received mammograms outside the health system without those results being incorporated into their electronic health records. Incomplete documentation, inconsistent data entry, and limitations in health information exchange could affect the accuracy of reported screening performance.';

ods text='Additionally, the observed relationships represent associations and do not establish causation. The reported odds should not be interpreted as equivalent changes in screening probability. Confidence intervals and p-values from the final regression output should also be reviewed to confirm the statistical significance and precision of each association.';

ods text=' ';

ods text='^{style [fontweight=bold fontsize=11pt]
Overall Conclusion
}';

ods text='The findings suggest that healthcare access, preventive care utilization, and patient engagement are important areas for further investigation and quality improvement. Healthcare leadership should consider targeted interventions addressing these areas while strengthening EHR documentation and data exchange processes. Combining improvements in healthcare delivery with improvements in data quality could help reduce screening disparities and ensure that organizational quality measures more accurately reflect the care patients receive.';

ods text='This interpretation is based on the analytical findings provided and has not been independently validated against the original SAS dataset or complete regression output.';


/*************************************************************************/
/* CLOSE ODS                                                            */
/*************************************************************************/

ods html close;
ods html close;
