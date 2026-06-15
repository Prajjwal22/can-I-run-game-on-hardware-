-- Expand the early catalog schema into the production-minded CYRI data model.
-- This migration assumes the original 20250620142215_init migration has run.

CREATE TYPE "RequirementTier" AS ENUM ('MINIMUM', 'RECOMMENDED');
CREATE TYPE "BenchmarkSourceType" AS ENUM ('WEBSITE', 'API', 'USER', 'MANUAL');
CREATE TYPE "BenchmarkSubmitterType" AS ENUM ('SCRAPED', 'USER', 'CURATED');
CREATE TYPE "CompatibilityVerdict" AS ENUM ('UNPLAYABLE', 'BELOW_MINIMUM', 'MINIMUM', 'RECOMMENDED', 'EXCELLENT', 'UNKNOWN');
CREATE TYPE "ScrapeJobKind" AS ENUM ('GPU_CATALOG', 'CPU_CATALOG', 'GAME_CATALOG', 'GAME_REQUIREMENTS', 'BENCHMARKS');
CREATE TYPE "ScrapeJobStatus" AS ENUM ('PENDING', 'RUNNING', 'SUCCEEDED', 'FAILED', 'PARTIAL');
CREATE TYPE "ScrapeLogLevel" AS ENUM ('DEBUG', 'INFO', 'WARN', 'ERROR');

ALTER TABLE "Game" RENAME COLUMN "developer" TO "developerName";
ALTER TABLE "Game" RENAME COLUMN "publisher" TO "publisherName";
ALTER TABLE "Game"
  ADD COLUMN "description" TEXT,
  ADD COLUMN "websiteUrl" TEXT,
  ADD COLUMN "coverImageUrl" TEXT,
  ADD COLUMN "rawMetadata" JSONB;

ALTER TABLE "GPU" RENAME COLUMN "rank" TO "performanceRank";
ALTER TABLE "GPU" RENAME COLUMN "score" TO "performanceScore";
ALTER TABLE "GPU"
  ADD COLUMN "manufacturer" TEXT,
  ADD COLUMN "architecture" TEXT,
  ADD COLUMN "boostClockMHz" INTEGER,
  ADD COLUMN "vulkan" TEXT,
  ADD COLUMN "cuda" TEXT,
  ADD COLUMN "shaderModel" TEXT,
  ADD COLUMN "memoryType" TEXT,
  ADD COLUMN "memoryBusBits" INTEGER,
  ADD COLUMN "bandwidthGbps" DOUBLE PRECISION,
  ADD COLUMN "rawMetadata" JSONB,
  ADD COLUMN "lastScrapedAt" TIMESTAMP(3),
  ADD COLUMN "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE "CPU" RENAME COLUMN "rank" TO "performanceRank";
ALTER TABLE "CPU" RENAME COLUMN "score" TO "performanceScore";
ALTER TABLE "CPU"
  ADD COLUMN "manufacturer" TEXT,
  ADD COLUMN "architecture" TEXT,
  ADD COLUMN "boostClockGHz" DOUBLE PRECISION,
  ADD COLUMN "gamingScore" DOUBLE PRECISION,
  ADD COLUMN "desktopScore" DOUBLE PRECISION,
  ADD COLUMN "rawMetadata" JSONB,
  ADD COLUMN "lastScrapedAt" TIMESTAMP(3),
  ADD COLUMN "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;

CREATE TABLE "BenchmarkSource" (
  "id" TEXT NOT NULL,
  "name" TEXT NOT NULL,
  "slug" TEXT NOT NULL,
  "type" "BenchmarkSourceType" NOT NULL,
  "baseUrl" TEXT,
  "reliabilityWeight" DOUBLE PRECISION NOT NULL DEFAULT 1,
  "notes" TEXT,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "BenchmarkSource_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "ScrapeJob" (
  "id" TEXT NOT NULL,
  "sourceId" TEXT,
  "kind" "ScrapeJobKind" NOT NULL,
  "status" "ScrapeJobStatus" NOT NULL DEFAULT 'PENDING',
  "targetUrl" TEXT,
  "startedAt" TIMESTAMP(3),
  "finishedAt" TIMESTAMP(3),
  "recordsFound" INTEGER NOT NULL DEFAULT 0,
  "recordsImported" INTEGER NOT NULL DEFAULT 0,
  "recordsFailed" INTEGER NOT NULL DEFAULT 0,
  "errorMessage" TEXT,
  "metadata" JSONB,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "ScrapeJob_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "BenchmarkRun" (
  "id" TEXT NOT NULL,
  "sourceId" TEXT NOT NULL,
  "scrapeJobId" TEXT,
  "sourceRunKey" TEXT,
  "capturedAt" TIMESTAMP(3) NOT NULL,
  "notes" TEXT,
  "rawPayload" JSONB,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "BenchmarkRun_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "ScrapeJobLog" (
  "id" TEXT NOT NULL,
  "scrapeJobId" TEXT NOT NULL,
  "level" "ScrapeLogLevel" NOT NULL,
  "message" TEXT NOT NULL,
  "context" JSONB,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "ScrapeJobLog_pkey" PRIMARY KEY ("id")
);

ALTER TABLE "GameRequirement"
  ADD COLUMN "sourceId" TEXT,
  ADD COLUMN "tier" "RequirementTier",
  ADD COLUMN "cpuId" TEXT,
  ADD COLUMN "gpuId" TEXT,
  ADD COLUMN "rawCpuName" TEXT,
  ADD COLUMN "rawGpuName" TEXT,
  ADD COLUMN "vramGB" INTEGER,
  ADD COLUMN "storageGB" INTEGER,
  ADD COLUMN "os" TEXT,
  ADD COLUMN "rawPayload" JSONB,
  ADD COLUMN "capturedAt" TIMESTAMP(3),
  ADD COLUMN "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;

UPDATE "GameRequirement"
SET
  "tier" = CASE
    WHEN "type"::TEXT = 'recommended' THEN 'RECOMMENDED'::"RequirementTier"
    ELSE 'MINIMUM'::"RequirementTier"
  END,
  "rawCpuName" = "cpuName",
  "rawGpuName" = "gpuName";

ALTER TABLE "GameRequirement"
  ALTER COLUMN "tier" SET NOT NULL,
  ALTER COLUMN "rawCpuName" SET NOT NULL,
  ALTER COLUMN "rawGpuName" SET NOT NULL,
  ALTER COLUMN "ramGB" DROP NOT NULL,
  DROP COLUMN "type",
  DROP COLUMN "cpuName",
  DROP COLUMN "gpuName";

ALTER TABLE "Benchmark" RENAME TO "GameGpuBenchmark";
ALTER TABLE "GameGpuBenchmark" RENAME COLUMN "avgFps" TO "averageFps";
ALTER TABLE "GameGpuBenchmark" RENAME COLUMN "setting" TO "graphicsPreset";
ALTER TABLE "GameGpuBenchmark"
  ADD COLUMN "benchmarkRunId" TEXT,
  ADD COLUMN "submitterType" "BenchmarkSubmitterType" NOT NULL DEFAULT 'SCRAPED',
  ADD COLUMN "submittedBy" TEXT,
  ADD COLUMN "minimumFps" DOUBLE PRECISION,
  ADD COLUMN "onePercentLowFps" DOUBLE PRECISION,
  ADD COLUMN "driverVersion" TEXT,
  ADD COLUMN "operatingSystem" TEXT,
  ADD COLUMN "notes" TEXT,
  ADD COLUMN "rawPayload" JSONB,
  ADD COLUMN "capturedAt" TIMESTAMP(3),
  ADD COLUMN "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  ALTER COLUMN "cpuId" DROP NOT NULL,
  DROP COLUMN "dataSource";

CREATE TABLE "CompatibilitySnapshot" (
  "id" TEXT NOT NULL,
  "gameId" TEXT NOT NULL,
  "gpuId" TEXT NOT NULL,
  "cpuId" TEXT,
  "generatedFromBenchmarkId" TEXT,
  "ramGB" INTEGER,
  "resolution" TEXT,
  "graphicsPreset" TEXT,
  "verdict" "CompatibilityVerdict" NOT NULL,
  "estimatedFps" DOUBLE PRECISION,
  "bottleneck" TEXT,
  "notes" TEXT,
  "inputSnapshot" JSONB,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "CompatibilitySnapshot_pkey" PRIMARY KEY ("id")
);

DROP TABLE "UserConfig";
DROP TYPE "RequirementType";

CREATE UNIQUE INDEX "BenchmarkSource_slug_key" ON "BenchmarkSource"("slug");
CREATE UNIQUE INDEX "BenchmarkRun_sourceId_sourceRunKey_key" ON "BenchmarkRun"("sourceId", "sourceRunKey");

CREATE INDEX "Game_name_idx" ON "Game"("name");
CREATE INDEX "Game_updatedAt_idx" ON "Game"("updatedAt");
CREATE INDEX "GPU_name_idx" ON "GPU"("name");
CREATE INDEX "GPU_manufacturer_idx" ON "GPU"("manufacturer");
CREATE INDEX "GPU_performanceRank_idx" ON "GPU"("performanceRank");
CREATE INDEX "GPU_updatedAt_idx" ON "GPU"("updatedAt");
CREATE INDEX "CPU_name_idx" ON "CPU"("name");
CREATE INDEX "CPU_manufacturer_idx" ON "CPU"("manufacturer");
CREATE INDEX "CPU_performanceRank_idx" ON "CPU"("performanceRank");
CREATE INDEX "CPU_updatedAt_idx" ON "CPU"("updatedAt");
CREATE INDEX "GameRequirement_gameId_tier_idx" ON "GameRequirement"("gameId", "tier");
CREATE INDEX "GameRequirement_cpuId_idx" ON "GameRequirement"("cpuId");
CREATE INDEX "GameRequirement_gpuId_idx" ON "GameRequirement"("gpuId");
CREATE INDEX "GameRequirement_sourceId_capturedAt_idx" ON "GameRequirement"("sourceId", "capturedAt");
CREATE INDEX "BenchmarkSource_name_idx" ON "BenchmarkSource"("name");
CREATE INDEX "BenchmarkSource_type_idx" ON "BenchmarkSource"("type");
CREATE INDEX "BenchmarkRun_sourceId_capturedAt_idx" ON "BenchmarkRun"("sourceId", "capturedAt");
CREATE INDEX "BenchmarkRun_scrapeJobId_idx" ON "BenchmarkRun"("scrapeJobId");
CREATE INDEX "BenchmarkRun_createdAt_idx" ON "BenchmarkRun"("createdAt");
CREATE INDEX "GameGpuBenchmark_gameId_gpuId_idx" ON "GameGpuBenchmark"("gameId", "gpuId");
CREATE INDEX "GameGpuBenchmark_gameId_resolution_graphicsPreset_idx" ON "GameGpuBenchmark"("gameId", "resolution", "graphicsPreset");
CREATE INDEX "GameGpuBenchmark_gpuId_createdAt_idx" ON "GameGpuBenchmark"("gpuId", "createdAt");
CREATE INDEX "GameGpuBenchmark_cpuId_idx" ON "GameGpuBenchmark"("cpuId");
CREATE INDEX "GameGpuBenchmark_benchmarkRunId_idx" ON "GameGpuBenchmark"("benchmarkRunId");
CREATE INDEX "GameGpuBenchmark_submitterType_createdAt_idx" ON "GameGpuBenchmark"("submitterType", "createdAt");
CREATE INDEX "CompatibilitySnapshot_gameId_gpuId_cpuId_idx" ON "CompatibilitySnapshot"("gameId", "gpuId", "cpuId");
CREATE INDEX "CompatibilitySnapshot_verdict_idx" ON "CompatibilitySnapshot"("verdict");
CREATE INDEX "CompatibilitySnapshot_createdAt_idx" ON "CompatibilitySnapshot"("createdAt");
CREATE INDEX "ScrapeJob_sourceId_createdAt_idx" ON "ScrapeJob"("sourceId", "createdAt");
CREATE INDEX "ScrapeJob_status_createdAt_idx" ON "ScrapeJob"("status", "createdAt");
CREATE INDEX "ScrapeJob_kind_createdAt_idx" ON "ScrapeJob"("kind", "createdAt");
CREATE INDEX "ScrapeJobLog_scrapeJobId_createdAt_idx" ON "ScrapeJobLog"("scrapeJobId", "createdAt");
CREATE INDEX "ScrapeJobLog_level_createdAt_idx" ON "ScrapeJobLog"("level", "createdAt");

ALTER TABLE "GameRequirement" ADD CONSTRAINT "GameRequirement_sourceId_fkey" FOREIGN KEY ("sourceId") REFERENCES "BenchmarkSource"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "GameRequirement" ADD CONSTRAINT "GameRequirement_cpuId_fkey" FOREIGN KEY ("cpuId") REFERENCES "CPU"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "GameRequirement" ADD CONSTRAINT "GameRequirement_gpuId_fkey" FOREIGN KEY ("gpuId") REFERENCES "GPU"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "BenchmarkRun" ADD CONSTRAINT "BenchmarkRun_sourceId_fkey" FOREIGN KEY ("sourceId") REFERENCES "BenchmarkSource"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "BenchmarkRun" ADD CONSTRAINT "BenchmarkRun_scrapeJobId_fkey" FOREIGN KEY ("scrapeJobId") REFERENCES "ScrapeJob"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "GameGpuBenchmark" ADD CONSTRAINT "GameGpuBenchmark_benchmarkRunId_fkey" FOREIGN KEY ("benchmarkRunId") REFERENCES "BenchmarkRun"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "CompatibilitySnapshot" ADD CONSTRAINT "CompatibilitySnapshot_gameId_fkey" FOREIGN KEY ("gameId") REFERENCES "Game"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "CompatibilitySnapshot" ADD CONSTRAINT "CompatibilitySnapshot_gpuId_fkey" FOREIGN KEY ("gpuId") REFERENCES "GPU"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "CompatibilitySnapshot" ADD CONSTRAINT "CompatibilitySnapshot_cpuId_fkey" FOREIGN KEY ("cpuId") REFERENCES "CPU"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "CompatibilitySnapshot" ADD CONSTRAINT "CompatibilitySnapshot_generatedFromBenchmarkId_fkey" FOREIGN KEY ("generatedFromBenchmarkId") REFERENCES "GameGpuBenchmark"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "ScrapeJob" ADD CONSTRAINT "ScrapeJob_sourceId_fkey" FOREIGN KEY ("sourceId") REFERENCES "BenchmarkSource"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "ScrapeJobLog" ADD CONSTRAINT "ScrapeJobLog_scrapeJobId_fkey" FOREIGN KEY ("scrapeJobId") REFERENCES "ScrapeJob"("id") ON DELETE CASCADE ON UPDATE CASCADE;
