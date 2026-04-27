
library(jsonlite)

folder_path <- "~/Downloads/Assignment3_JSONs"
if(!dir.exists(folder_path)) {
  dir.create(folder_path)
}

nodes <- c("cresselia", "darkrai", "mewtwo", "lugia")
seqfu_results <- c("OK PE", "OK PE", "OK PE", "FAIL PE", "OK PE") # Mostly OK, some fails

for(i in 1:100) {
  
  current_node <- sample(nodes, 1)
  current_seqfu <- sample(seqfu_results, 1)
  file_size <- floor(runif(1, min=1000000000, max=5000000000)) # Random size in bytes
  
  log_data <- list(
    `@context` = "http://www.w3.org/ns/prov#",
    `@id` = paste0("urn:uuid:random-", i),
    `@type` = "Activity",
    label = paste0("Processament complet de 3D_107_S", i),
    startTime = "2026-03-31T11:00:00Z",
    endTime = "2026-03-31T11:05:00Z",
    executionNode = current_node,
    sourceDirectory = "/data/input/",
    destinationDirectory = paste0("/data/output/3D_107_S", i),
    wasAssociatedWith = list(
      list(`@type` = "SoftwareAgent", label = "seqfu", version = "1.22.3"),
      list(`@type` = "SoftwareAgent", label = "sha256sum", version = "8.32"),
      list(`@id` = "urn:person:salle_alumni", `@type` = "Person", label = "Usuari executor")
    ),
    generated = list(
      list(`@type` = "Entity", label = "Verificació SHA256", value = "La suma coincide"),
      list(`@type` = "Entity", label = "Verificació Seqfu", value = current_seqfu),
      list(`@type` = "Entity", label = "FASTQ Files", totalSizeBytes = as.character(file_size), fileCount = "2")
    )
  )
  
  file_name <- file.path(folder_path, paste0("log_", i, ".json"))
  write_json(log_data, file_name, auto_unbox = TRUE, pretty = TRUE)
}

print(paste("Successfully CREATED 100 JSON files in", folder_path))

library(mongolite)

my_db <- mongo(collection = "ProvenanceLogs", 
               db = "GenomicDashboard", 
               url = "mongodb://localhost:27017")

folder_path <- "~/Downloads/Assignment3_JSONs"
json_files <- list.files(path = folder_path, pattern = "\\.json$", full.names = TRUE)

for (file in json_files) {
  raw_json <- paste(readLines(file, warn = FALSE), collapse = "")
  my_db$insert(raw_json)
}

print(paste("Success! UPLOADED", length(json_files), "files to MongoDB."))