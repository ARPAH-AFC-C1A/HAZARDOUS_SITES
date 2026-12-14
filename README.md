# **Understanding Hazardous Site Data**

*A primer for the hazardous site area-level enhancement data sets: Where hazardous site data come from, how its tables work, how to link them to further information, and what the known caveats are.*

# 1. Purpose of this document

This is a working reference for anyone pulling or reviewing area-level Hazardous Site data. It's meant to sit alongside the variable summary workbook and answer the "why this table, why this caveat" questions before they come up individually. It's not a replacement for the EPA references linked in Section 7.

“Hazardous_Sites.R” contains code for cleaning the raw data files.

# 2. The EPA’s Databases

The Environmental Protection Agency’s (EPA) is the main data source for tracking contaminants such as “brownfields,” “superfund sites,” “toxic release institutions” (or TRIs), and other emissions.

The Assessment, Cleanup, Redevelopment Exchange System (ACRES) database is the main source for brownfield data. Information about downloading ACRES data can be found here: <https://www.epa.gov/cleanups/cimc-how-download-data>. After downloading site information, one can click on “Click for More Brownfields Info” to download geographic information. We included the following characteristics: “Cooperative Agreement Recipient Information,” “Property Background Information,” “Property Geographic Information,” “Environment Assessment Information,” and “Contaminants and Media Affected Information.”

Toxics Release Inventory (TRI) information can be downloaded here: <https://www.epa.gov/toxics-release-inventory-tri-program/tri-basic-data-files-calendar-years-1987-present>.

Superfund sites can be downloaded here: <https://cumulis.epa.gov/supercpad/cursites/srchsites.cfm>. Latitude and Longitude coordinates can be downloaded here: <https://enviro.epa.gov/envirofacts/sems/search>.

The National Emissions Inventory can be found here: <https://www.epa.gov/air-emissions-inventories/national-emissions-inventory-nei>.

# 3. What is included

Brownfields are defined as “real property, the expansion, redevelopment, or reuse of which may be complicated by the presence or potential presence of a hazardous substance, pollutant, or contaminant.” Since 1995, the EPA’s Brownfields Program has tracked brownfield sites and provided grants and seed money to clean and redevelop these sites. Examples of brownfields include gas stations, factories, dry cleaning facilities, factories, landfills, ash ponds, and mining sites.

Brownfields are generally commercial sites that may be contaminated with arsenic, asbestos, lead, petroleum and hydrocarbons, polycyclic aromatic hydrocarbons (PAHs), polychlorinated biphenyls (PCBs), volatile organic compounds, cadmium, chromium, dioxin, mercury, pesticides, or other contaminants.

Superfund sites are defined as locations where “commercial or industrial wastes have been mismanaged and pose unacceptable risks to human health and the environment.” In 1980, Congress established the Comprehensive Environmental Response, Compensation, and Liability Act (CERCLA) with the purpose of cleaning up contaminated sites. CERCLA establishes “prohibitions and requirements” and assigns liability for closed or abandoned hazardous waste sites. When there is “no viable responsible party”, CERCLA provides funds – collected through taxes on chemical and petroleum industries – to clean up these sites, leading to its common name of “Superfund.” Examples of superfund sites include factories, military sites, mines, and oil spills.

In 1983, the EPA created the “National Priorities List” (NPL), which categorized 406 sites as the highest priority for cleanup (and likely most toxic sites). The NPL sites can qualify for funding for long-term remedial actions. The EPA also conducts a Hazardous Ranking System (HRS) which allows for identification of the most hazardous sites.

The EPA’s Toxic Release Inventory (TRI) program documents pollutants for roughly 800 chemicals from *operating* factories. In certain sectors, facilities that release, treat, or recycle chemicals are required to report details on these chemicals to the EPA. Examples of TRI sites include manufacturing sites and natural gas processing facilities. The TRI program was established through the 1986 Emergency Planning and Community Right-to-Know Act, which provided a government mandate for public information on these hazards.

TRI is a mandatory program for qualifying manufacturing sectors. TRI data are **annual** (collected in July each year), **multimedia** (reflecting chemical emissions to air, water, and land), and **broad** (capturing a wide array of pollutants). For more on TRI sites, see [here](https://www.epa.gov/toxics-release-inventory-tri-program/what-toxics-release-inventory).

The National Emissions Inventory (NEI) measure air emissions from 1990 onward. These data are categorized into one of the following:

- Point sources, such as electric power plants, airports, and commercial facilities.

- Nonpoint sources, such as residential heating, asphalt paving, and solvent use.

- Onroad sources, including emissions from onroad vehicles.

- Nonroad sources, including construction equipment, lawn and garden equipment, trains and boats.

- Fire sources, including both wild and prescribed fires.

For more on NEI sites, see [here](https://www.epa.gov/air-emissions-inventories/national-emissions-inventory-nei).

The following table compares the data from these three programs:

|                            | Brownfields                               | Superfund                                                                    | TRI                  | NEI                                                               |
|----------------------------|-------------------------------------------|------------------------------------------------------------------------------|----------------------|-------------------------------------------------------------------|
| Year data collection began | 1995                                      | 1980                                                                         | 1986                 | 1990                                                              |
| Routine data collection    | No                                        | No (but observe if site added/dropped from Superfund list or NPL)            | Annual               | First in 1990, annually 1996-2002, every three years 2002-current |
| Site type                  | Spill or Defunct                          | Spill or Defunct                                                             | Spill or Operational | Operational                                                       |
| Completeness               | ~5-10%                                    | 100% of federal prioritized sites (but likely missing other hazardous sites) | Close to 100%?       | May vary across state/locality/tribe                              |
| Examples                   | Former gas station, dry cleaning facility | Former military installation                                                 | Current factory      | Airport, vehicles, commercial factory, fire                       |

# 4. What isn’t included

The ACRES database identifies over 40,000 brownfield sites. However, there are an estimated 450,000 – 1 million brownfield sites in existence nationwide (see [the EPA's Brownfield FAQs](https://19january2021snapshot.epa.gov/brownfields/frequently-asked-questions_.html#Without%20a%20national%20inventory%20of%20all%20brownfield%20sites,%20why%20does%20EPA%20think%20there%20could%20be%20somewhere%20between%20450,000-1%20million%20brownfield%20sites%20in%20the%20U.S.?)). The ACRES dataset only contains brownfields that have received federal funding for remediation efforts, which is a key limitation and selection issue of these data.

The TRI data include facilities that produce at least 100 pounds of pollution.

# 5. Defining Spatial Exposure

Studies have measured spatial exposure to TRI, Brownfield, Superfund, and NEI sites at various levels of proximity.

We follow Malik et al (2026) who measure *acute* exposure at ¼ mile (or ~400m). However, users may wish to study exposures at different levels. The table below highlights some of the prominent studies documenting effects at varying distances.

| Citation                               | Hazardous Site      | Distance               | Effects Documented                                                                                      |
|----------------------------------------|---------------------|------------------------|---------------------------------------------------------------------------------------------------------|
| (Persico and Venator 2021)             | TRI Facility        | 1 mile                 | 0.024 standard deviation lower test scores, increased likelihood of suspension, drop in school rankings |
| (Chen, Luo, and Hendryx 2015)          | TRI Facility        | Facility within county | Higher rates of total and cardiovascular mortality                                                      |
| (Currie et al. 2015)                   | TRI Facility        | 1 mile                 | 0.03 increase in probability of low birthweight birth                                                   |
| (Persico, Figlio, and Roth 2020)       | Superfund Sites     | 2 miles                | Cognitive and behavioral outcomes                                                                       |
| (Currie, Greenstone, and Moretti 2011) | NPL Superfund Sites | 2km                    | 20-25% increase in risk of congenital abnormalities                                                     |
| (Slawsky et al. 2022)                  | Brownfields         | 2000m                  | Birth defects, especially cardiovascular and external defects                                           |
| (Lodge et al. 2020)                    | Brownfields         | 200m                   | 0.30 (log<sub>e</sub>-unit decrease in sjTRECs per million whole blood cells                            |

# 6. Temporal Availability and Caveats

The NEI is collected from states, localities, and tribal sources, which vary in what they consider point sources. For example, some states voluntarily provide data on sources such as dry cleaners, gas stations, and livestock facilities, which are generally captured as nonpoint sources.

California has a different onroad pollution model than other states, which use the MOVES model.

# 7. Additional Documentation

Superfund Documentation: [here](https://www.epa.gov/cleanups/cleanups-my-community-about-data#superfund)

Brownfield Documentation: [here](https://www.epa.gov/cleanups/cleanups-my-community-about-data#brownfields)

TRI Documentation: [2024](https://www.epa.gov/system/files/documents/2025-09/basic_data_files_documentation_august_2024.pdf) (most current)

NEI Documentation: [2011](https://www.epa.gov/air-emissions-inventories/2011-national-emissions-inventory-nei-technical-support-document), [2014](https://www.epa.gov/air-emissions-inventories/2014-national-emissions-inventory-nei-technical-support-document-tsd), [2017](https://www.epa.gov/sites/default/files/2021-02/documents/nei2017_tsd_full_jan2021.pdf), [2020](https://www.epa.gov/air-emissions-inventories/2020-national-emissions-inventory-nei-technical-support-document-tsd), [2023](https://gaftp.epa.gov/Air/nei/2023/doc/TSD/)

# **References**

Chen, Bo-chiuan, Juhua Luo, and Michael Hendryx. 2015. “Zinc Compound Air Releases from Toxics Release Inventory Facilities and Cardiovascular Disease Mortality Rates.” *Environmental Research* 142:96–103. doi:10.1016/j.envres.2015.06.022.

Currie, Janet, Lucas Davis, Michael Greenstone, and Reed Walker. 2015. “Environmental Health Risks and Housing Values: Evidence from 1,600 Toxic Plant Openings and Closings.” *American Economic Review* 105(2):678–709. doi:10.1257/aer.20121656.

Currie, Janet, Michael Greenstone, and Enrico Moretti. 2011. “Superfund Cleanups and Infant Health.” *American Economic Review* 101(3):435–41. doi:10.1257/aer.101.3.435.

Lodge, Evans K., Lawrence S. Engel, Sara Ferrando-Martínez, Derek Wildman, Monica Uddin, Sandro Galea, and Allison E. Aiello. 2020. “The Association between Residential Proximity to Brownfield Sites and High-Traffic Areas and Measures of Immunity.” *Journal of Exposure Science & Environmental Epidemiology* 30(5):824–34. doi:10.1038/s41370-020-0226-2.

Malik, Sohil, Matthew A. Kraft, and Grace T. Falken. 2026. “US Schools’ Proximity to Environmental Hazard Sites: A National Analysis.” *Proceedings of the National Academy of Sciences* 123(33):e2609567123. doi:10.1073/pnas.2609567123.

Persico, Claudia, David Figlio, and Jeffrey Roth. 2020. “The Developmental Consequences of Superfund Sites.” *Journal of Labor Economics* 38(4):1055–97. doi:10.1086/706807.

Persico, Claudia L., and Joanna Venator. 2021. “The Effects of Local Industrial Pollution on Students and Schools.” *Journal of Human Resources* 56(2):406–45. doi:10.3368/jhr.56.2.0518-9511R2.

Slawsky, Erik D., Anne M. Weaver, Thomas J. Luben, and Kristen M. Rappazzo. 2022. “A Cross-Sectional Study of Brownfields and Birth Defects.” *Birth Defects Research* 114(5–6):197–207. doi:10.1002/bdr2.1992.
