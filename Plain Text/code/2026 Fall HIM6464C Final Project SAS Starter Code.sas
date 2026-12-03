/************************************************************/
/* PART 2: ANALYSIS */
/************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] Methods}

Data Preparation and Formats";

ods text="
Data were reviewed using PROC CONTENTS and PROC FREQ
to verify variable coding, completeness, and
distribution characteristics. Variable labels were
applied to improve readability, and a custom format
was created for No_Show_History to provide descriptive
reporting categories.";

/* Review dataset structure */

proc contents data=final.bc;
run;

/* Review variable distributions */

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

/* Create formats */

proc format;
value noshowfmt
    0 = "0 Missed Appointments"
    1 = "1 Missed Appointment"
    2 = "2 Missed Appointments";
run;

/* Apply labels and formats */

data bc_data;
    set final.bc;

    label
        Patient_ID                   = "Patient Identifier"
        Age                          = "Patient Age (Years)"
        Race_Ethnicity               = "Race/Ethnicity"
        Insurance                    = "Primary Insurance Type"
        Rural_Urban                  = "Residence Classification"
        Clinic_ID                    = "Clinic Identifier"
        Annual_Wellness_Visit        = "Annual Wellness Visit Completed"
        No_Show_History              = "Number of Missed Appointments"
        PCP_Assigned                 = "Primary Care Provider Assigned"
        Reminder_Sent                = "Screening Reminder Sent"
        Up_To_Date_Screening         = "Up-to-Date on Breast Cancer Screening"
        Prior_Imaging_Outside_System = "Prior Imaging Completed Outside Health System"
        Prior_Imaging_Available      = "Prior Imaging Available to Clinicians"
        Callback_Required            = "Callback Required After Screening"
        Additional_Imaging           = "Additional Imaging Performed"
        Biopsy_Recommended           = "Biopsy Recommended"
        Follow_Up_Completed          = "Follow-Up Completed"
        HIE_Connected                = "Health Information Exchange Connected"
        Imaging_Record_Complete      = "Imaging Record Complete"
        EHR_Data_Validated           = "Electronic Health Record Data Validated"
        Missed_Screening_Opportunity = "Missed Screening Opportunity"
        Potential_Data_Quality_Issue = "Potential Data Quality Issue";

    format No_Show_History noshowfmt.;
run;


/*************************************************************************/
/* TABLE 1: DESCRIPTIVE ANALYSIS                                        */
/*************************************************************************/

title1 "Table 1. Study Population Characteristics";

ods text="
^{style [fontweight=bold fontsize=12pt] Table 1. Study Population Characteristics}

Table 1 summarizes the demographic and healthcare
utilization characteristics of patients included in
the breast cancer screening analysis.";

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

ods text="
The study population included 500 patients eligible
for breast cancer screening. Patient demographic,
insurance, geographic, and healthcare utilization
characteristics are summarized above. The descriptive
analysis provides context for evaluating factors
associated with breast cancer screening compliance,
including prior imaging completed outside the health
system.";

data Table1_StudyPopulation;
    set bc_data;

    keep Age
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


/************************************************************************/
/* TABLE 2: RESEARCH QUESTION ANALYSIS                                  */
/************************************************************************/

title1 "Table 2. Association Between Prior Imaging Outside the Health System and Screening Status";

proc freq data=bc_data;
    tables Prior_Imaging_Outside_System*
           Up_To_Date_Screening / chisq;
run;

ods text="
Table 2 presents the relationship between prior imaging
completed outside the health system and up-to-date breast
cancer screening status. A chi-square test was performed
to evaluate whether screening status differed between
patients with and without prior outside-system imaging.";


/*************************************************************************/
/* GRAPH 1: SCREENING STATUS BY PRIOR OUTSIDE IMAGING                                                             */
/*************************************************************************/

title1 "Figure 1. Breast Cancer Screening Status by Prior Imaging Outside the Health System";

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
compliance.";


proc freq data=bc_data noprint;
    tables Prior_Imaging_Outside_System*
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
/* GRAPH 2: BREAST CANCER SCREENING STATUS BY ANNUAL WELLNESS VISIT                                                           */
/*************************************************************************/

title1 "Figure 2. Breast Cancer Screening Status by Annual Wellness Visit Completion";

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
cancer screening guidelines.";


/*************************************************************************/
/* CRUDE LOGISTIC REGRESSION                                            */
/*************************************************************************/

title1 "Crude Logistic Regression";

proc logistic data=bc_data descending;

    class Prior_Imaging_Outside_System (ref='No') /
          param=ref;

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
unadjusted model.";


/*************************************************************************/
/* ADJUSTED LOGISTIC REGRESSION                                         */
/*************************************************************************/

title1 "Adjusted Logistic Regression";

proc logistic data=bc_data descending;

    class
        Prior_Imaging_Outside_System (ref='No')
        Insurance (ref='Commercial')
        Rural_Urban (ref='Urban')
        Annual_Wellness_Visit (ref='No')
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
95% CI: 1.008-2.441, p=0.0461). Rurality (OR=0.607,
95% CI: 0.393-0.937, p=0.0240) and no-show history
(OR=0.740, 95% CI: 0.565-0.969, p=0.0288) were also
significantly associated with screening compliance.";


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

ods escapechar='^';

ods text = '^{style [fontweight=bold fontsize=14pt] Executive Recommendation}';

ods text = '^{style [fontweight=bold fontsize=12pt] 1. Summary of Findings}';

ods text = 'The analysis examined whether patients who previously completed breast imaging outside the health system were less likely to be documented as up to date on breast cancer screening. Of the 500 patients included in the study, 76.4% were documented as up to date, while 23.6% were not. Although patients with prior outside-system imaging had slightly lower documented screening rates than those without outside-system imaging, the difference was not statistically significant. This finding remained consistent after adjusting for age, insurance type, rurality, annual wellness visit completion, and no-show history (Davis et al., 2026).';

ods text = 'While the findings did not statistically support the original hypothesis, the analysis identified three other factors that deserve the attention of healthcare leadership. Patients living in rural areas had 39.3% lower odds of being documented as up to date on breast cancer screening, while patients who completed an annual wellness visit had 56.8% higher odds. Additionally, each missed appointment was associated with a 26% decrease in the odds of being documented as up to date (Davis et al., 2026).';

ods text = 'These findings suggest that healthcare access, preventive care utilization, and patient engagement may play an important role in documented breast cancer screening compliance. Focusing improvement efforts on these areas could help the health system address screening gaps and improve preventive care among eligible patients.';


/* SECTION 2: RECOMMENDED INTERVENTIONS */

ods text = '^{style [fontweight=bold fontsize=12pt] 2. Recommended Interventions}';

ods text = '^{style [fontweight=bold] Improve Access to Breast Cancer Screening in Rural Communities}';

ods text = 'The organization should consider partnering with local healthcare facilities and offering mobile mammography services in rural communities. Our analysis found that rural patients had 39.3% lower odds of being documented as up to date on breast cancer screening (Davis et al., 2026). Sprague et al. (2021) identified travel distance and limited access to healthcare services as barriers to breast cancer care in rural areas. Bringing screening services closer to patients could reduce transportation barriers, increase screening participation, and help address disparities between rural and urban populations.';

ods text = '^{style [fontweight=bold] Incorporate Breast Cancer Screening into Annual Wellness Visits}';

ods text = 'Patients who completed an annual wellness visit had 56.8% higher odds of being documented as up to date on breast cancer screening (Davis et al., 2026). The organization should use these visits as an opportunity to review screening history, educate patients, and schedule mammograms when needed. EHR reminders could also notify providers when patients are due for screening. The Centers for Disease Control and Prevention (CDC, 2026b) supports the use of provider reminders to increase screening participation. This approach could reduce missed opportunities for preventive care.';

ods text = '^{style [fontweight=bold] Strengthen Patient Outreach and Follow-Up Processes}';

ods text = 'Each missed appointment was associated with a 26% decrease in the odds of being documented as up to date (Davis et al., 2026). The organization should implement an EHR-based follow-up system that identifies patients with overdue screenings or missed appointments. Automated reminders, personal phone calls, and scheduling assistance could help patients overcome barriers to completing screenings. The CDC (2026a) identifies patient reminders as an effective strategy for increasing cancer screening participation. Assigning staff to monitor outstanding referrals and abnormal imaging results could also improve continuity of care and reduce the risk of delayed diagnoses.';


/* SECTION 3: DATA INFRASTRUCTURE RECOMMENDATIONS */

ods text = '^{style [fontweight=bold fontsize=12pt] 3. Data Infrastructure Recommendations}';

ods text = 'The organization should establish standardized documentation practices within the EHR to improve the accuracy and completeness of breast cancer screening data. This could include designated fields for screening dates, imaging results, outside-system imaging, and follow-up status. Strengthening health information exchange with outside healthcare facilities and establishing a process for reviewing and reconciling external imaging records would help distinguish patients who are overdue for screening from those who have completed screening elsewhere but whose records are incomplete.';

ods text = 'The Harvard EHR case study demonstrated how an automated reporting error resulted in incorrect mammogram results being communicated to a patient and her provider, contributing to an 18-month delay in breast cancer diagnosis (MacCready, 2025). To reduce the risk of similar incidents, the organization should regularly review EHR templates and automated reporting processes, notify providers of unfinished reports, and ensure that imaging results are finalized before being communicated to patients.';

ods text = 'The organization should also develop a quality monitoring dashboard that allows leadership to track screening rates by geographic location, annual wellness visit completion, and missed appointment history. The dashboard should identify missing imaging records and unresolved abnormal results that require follow-up. Regular data validation would help ensure that the information being reported is accurate and allow leadership to identify disparities, prioritize resources, and make more informed decisions about future quality improvement initiatives.';


/* SECTION 4: MEASURING SUCCESS */

ods text = '^{style [fontweight=bold fontsize=12pt] 4. Measuring Success}';

ods text = 'To determine whether the recommended interventions are effective, leadership should monitor the following three metrics over the next year. These metrics would help the organization evaluate its progress, identify areas that still need attention, and determine whether additional resources are needed.';

/* Create the performance metrics table */

data work.exec_metrics;
    length Metric $100 Why_It_Matters $300
           Desired_Direction $20;

    Metric = 'Documented breast cancer screening completion rate';
    Why_It_Matters = 'Measures the percentage of eligible patients documented as up to date on breast cancer screening. The current rate is 76.4% (Davis et al., 2026).';
    Desired_Direction = 'Increase';
    output;

    Metric = 'Rural-urban breast cancer screening gap';
    Why_It_Matters = 'Compares documented screening rates between rural and urban patients to determine whether screening disparities are decreasing.';
    Desired_Direction = 'Decrease';
    output;

    Metric = 'Missed appointment rate';
    Why_It_Matters = 'Helps evaluate whether patient outreach, appointment reminders, and scheduling improvements are reducing missed appointments.';
    Desired_Direction = 'Decrease';
    output;
run;

proc report data=work.exec_metrics nowd
    style(report)=[width=100%]
    style(header)=[fontweight=bold]
    style(column)=[vjust=top];

    columns Metric Why_It_Matters Desired_Direction;

    define Metric / display 'Metric'
        style(column)=[cellwidth=28%];

    define Why_It_Matters / display 'Why It Matters'
        style(column)=[cellwidth=54%];

    define Desired_Direction / display 'Desired Direction'
        style(column)=[cellwidth=18% just=center];
run;

ods text = 'Leadership should review these metrics quarterly, compare results with baseline performance, and make adjustments to the recommended interventions as needed.';


/* SECTION 5: FINAL RECOMMENDATION */

ods text = '^{style [fontweight=bold fontsize=12pt] 5. Final Recommendation}';

ods text = 'Based on our findings, we recommend that the Chief Quality Officer invest organizational resources in improving access to breast cancer screening, strengthening patient outreach, and enhancing EHR infrastructure. Our analysis identified rurality, annual wellness visit completion, and missed appointments as significant factors associated with documented screening status (Davis et al., 2026).';

ods text = 'The findings from Sprague et al. (2021) support addressing barriers to care in rural communities, while the Harvard EHR case study highlights the importance of accurate documentation and reliable reporting processes (MacCready, 2025). Investing in these areas could help reduce screening disparities, improve patient safety, and strengthen the reliability of organizational quality measures. Leadership should continue monitoring performance to ensure resources are being used effectively and improvements are sustained.';


/* REFERENCES */

ods text = '^{style [fontweight=bold fontsize=12pt] References}';

ods text = 'Centers for Disease Control and Prevention. (2026a, September 17). ^{style [fontstyle=italic] Client (patient) reminders}. https://www.cdc.gov/cancer/php/interventions/client-reminders.html';

ods text = 'Centers for Disease Control and Prevention. (2026b, September 17). ^{style [fontstyle=italic] Provider reminders}. https://www.cdc.gov/cancer/php/interventions/provider-reminders.html';

ods text = 'Davis, S., Parys, J., & Smith, K. (2026). ^{style [fontstyle=italic] Evidence-based quality improvement analytics project: Breast cancer screening performance} [Unpublished SAS analytical report]. University of Central Florida. https://github.com/Skdavis02/HIM6464_Final_Project_Group8';

ods text = 'MacCready, J. C. (2025, September 10). ^{style [fontstyle=italic] Delayed breast cancer diagnosis due to automated EHR report error}. CRICO. https://www.rmf.harvard.edu/Risk-Prevention-and-Education/Case-Study-Catalog-Page/Case-Study/2025/Delayed-Breast-Cancer-Diagnosis-due-to-Automated-EHR-Report-Error';

ods text = 'Sprague, B. L., Ahern, T. P., Herschorn, S. D., Sowden, M., Weaver, D. L., & Wood, M. E. (2021). Identifying key barriers to effective breast cancer control in rural settings. ^{style [fontstyle=italic] Preventive Medicine, 152}(Pt. 2), Article 106741. https://doi.org/10.1016/j.ypmed.2021.106741';


/*************************************************************************/
/* PART 5: AI EVALUATION			                                     */
/*************************************************************************/

ods text = '^{style [fontweight=bold fontsize=14pt] AI Evaluation}';

ods text = 'I selected ChatGPT to assist with developing the Executive Recommendation based on my experience comparing ChatGPT, Microsoft Copilot, and Claude earlier in the semester. Although all three platforms provided useful information, I felt that ChatGPT did the best job of organizing information, explaining key findings, and connecting related topics. For this project, ChatGPT helped organize our analytical findings, develop recommendations based on those findings, and present the information in a way that would be appropriate for the Chief Quality Officer and the organization''s Quality Improvement Committee. It also helped identify opportunities to strengthen the recommendations by connecting our findings to existing literature, EHR documentation practices, and patient safety concerns. Overall, the output was appropriate for the intended audience because it focused on the major findings and actionable recommendations rather than overwhelming leadership with technical or statistical information.';

ods text = 'Although ChatGPT was helpful throughout this process, the output still required human review and verification. One area that needed additional attention was the distinction between actual breast cancer screening completion and documented screening status within the EHR. This distinction is important because incomplete records do not necessarily mean that a patient has not completed screening. Statistical findings, interpretations, and references also required verification to ensure that the recommendations accurately reflected our analysis and the supporting literature. Another potential concern was that AI could overstate the relationship between variables or present an association as causation. Throughout the process, I reviewed and revised the AI-generated content to ensure that it aligned with our findings and the purpose of the project. This experience reinforced the importance of using generative AI as a supporting tool rather than a replacement for human judgment, critical thinking, and data validation.';

/*************************************************************************/
/* CLOSE ODS                                                            */
/*************************************************************************/

ods html close;
