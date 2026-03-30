library(readxl)
library(FactoMineR)  # Para PCA
library(factoextra)  # Visualizaciones
library(cluster)     # Para k-means
library(dplyr)
datos <- read_excel("PATCH_ID.original_datos_crudos.xlsx")
