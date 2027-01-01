# Makes patient.tsv: clinical table of TCGA-HNSC from the public cBioPortal API, one row per patient.
# Usage: Rscript download_patient.R [output file]   (default: data/tcga_hnsc/patient.tsv; an existing file is not overwritten)
library(data.table)

args <- commandArgs(trailingOnly = T)
OUT_PATH <- path.expand(if (length(args) > 0) args[[1]] else "data/tcga_hnsc/patient.tsv")
if (file.exists(OUT_PATH)) stop("File exists: ", OUT_PATH)

read_cbioportal <- function(study, type) {
  url <- paste0("https://www.cbioportal.org/api/studies/", study, "/clinical-data?clinicalDataType=", type, "&projection=SUMMARY")
  as.data.table(jsonlite::fromJSON(url))[, .(patient = patientId, field = clinicalAttributeId, value)]
}

PATIENT_FIELDS <- c(
  "SUBTYPE", "HPV_STATUS_pub", "OS_MONTHS", "OS_STATUS", "DSS_MONTHS", "DSS_STATUS", "PFS_MONTHS", "PFS_STATUS", "AGE", "SEX",
  "AJCC_PATHOLOGIC_TUMOR_STAGE", "PATH_N_STAGE", "PATH_T_STAGE", "ICD_10", "BUFFA_HYPOXIA_SCORE", "RADIATION_THERAPY"
)
SAMPLE_FIELDS <- c("GRADE", "ANEUPLOIDY_SCORE", "TMB_NONSYNONYMOUS", "TUMOR_TYPE")

# TCGA PanCancer Atlas study: all fields except HPV_STATUS_pub, which comes from the 2015 TCGA paper
published <- read_cbioportal("hnsc_tcga_pub", "PATIENT")
published[["field"]] <- paste0(published$field, "_pub")
long <- rbind(
  read_cbioportal("hnsc_tcga_pan_can_atlas_2018", "PATIENT"),
  read_cbioportal("hnsc_tcga_pan_can_atlas_2018", "SAMPLE")[field %in% SAMPLE_FIELDS],
  published
)

patient_dt <- dcast(long, patient ~ field, value.var = "value", fun.aggregate = \(x) x[length(x)], fill = NA)
patient_dt <- patient_dt[, c("patient", PATIENT_FIELDS, SAMPLE_FIELDS), with = F]
dir.create(dirname(OUT_PATH), showWarnings = F, recursive = T)
fwrite(patient_dt, OUT_PATH, sep = "\t", na = "NA", quote = F)
print(patient_dt[, .N, by = SUBTYPE])
