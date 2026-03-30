library(readxl)
library(dplyr)
library(cluster)

# LIMPIAR todo primero
rm(list=ls())

# CÓDIGO ULTRA-SIMPLE (3 líneas clave)
datos <- read_excel("PATCH_ID.original_datos_crudos.xlsx")
metricas <- datos %>% select(AREA, SHAPE, CIRCLE, CORE, NCORE, CAI, ENN, ECON) %>% scale()
set.seed(123); k3 <- kmeans(metricas, 3, nstart=25); datos$cluster <- k3$cluster

# CENTROIDES CON dplyr (NO aggregate)
centroides <- datos %>%
  group_by(cluster) %>%
  summarise(across(AREA:ECON, mean, .names = "media_{.col}")) %>%
  mutate(
    score_apto = 
      media_AREA/max(datos$AREA) + media_CIRCLE + media_CORE/max(datos$CORE) + media_CAI/100 +
      (1-media_SHAPE/max(datos$SHAPE)) + (1-media_ENN/max(datos$ENN)) + (1-media_ECON/100) + 
      (1-media_NCORE/max(datos$NCORE))
  ) %>%
  arrange(desc(score_apto))

print(centroides)

# Etiquetar (orden por score)
orden_map <- match(datos$cluster, centroides$cluster)
datos$Clase_Final <- factor(c("Apto", "Sensible", "Crítico")[orden_map], 
                           levels = c("Apto", "Sensible", "Crítico"))

table(datos$Clase_Final)
write.csv(datos, "parches_SIN_ERROR.csv", row.names = FALSE)
print("¡LISTO SIN ERRORES!")
