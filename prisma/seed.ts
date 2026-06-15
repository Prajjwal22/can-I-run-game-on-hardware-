import {
  BenchmarkSourceType,
  PrismaClient,
  RequirementTier,
} from '@prisma/client';

const prisma = new PrismaClient();

const gpus = [
  { name: 'GeForce GTX 1060 6 GB', slug: 'geforce-gtx-1060-6-gb', manufacturer: 'NVIDIA', vramGB: 6, releaseYear: 2016, performanceRank: 160 },
  { name: 'GeForce GTX 1070', slug: 'geforce-gtx-1070', manufacturer: 'NVIDIA', vramGB: 8, releaseYear: 2016, performanceRank: 135 },
  { name: 'GeForce GTX 1660 SUPER', slug: 'geforce-gtx-1660-super', manufacturer: 'NVIDIA', vramGB: 6, releaseYear: 2019, performanceRank: 125 },
  { name: 'GeForce RTX 2060', slug: 'geforce-rtx-2060', manufacturer: 'NVIDIA', vramGB: 6, releaseYear: 2019, performanceRank: 110 },
  { name: 'GeForce RTX 3060 12 GB', slug: 'geforce-rtx-3060-12-gb', manufacturer: 'NVIDIA', vramGB: 12, releaseYear: 2021, performanceRank: 90 },
  { name: 'GeForce RTX 3070', slug: 'geforce-rtx-3070', manufacturer: 'NVIDIA', vramGB: 8, releaseYear: 2020, performanceRank: 65 },
  { name: 'GeForce RTX 4060', slug: 'geforce-rtx-4060', manufacturer: 'NVIDIA', vramGB: 8, releaseYear: 2023, performanceRank: 82 },
  { name: 'GeForce RTX 4070', slug: 'geforce-rtx-4070', manufacturer: 'NVIDIA', vramGB: 12, releaseYear: 2023, performanceRank: 45 },
  { name: 'Radeon RX 580', slug: 'radeon-rx-580', manufacturer: 'AMD', vramGB: 8, releaseYear: 2017, performanceRank: 165 },
  { name: 'Radeon RX 5700 XT', slug: 'radeon-rx-5700-xt', manufacturer: 'AMD', vramGB: 8, releaseYear: 2019, performanceRank: 95 },
  { name: 'Radeon RX 6600', slug: 'radeon-rx-6600', manufacturer: 'AMD', vramGB: 8, releaseYear: 2021, performanceRank: 115 },
  { name: 'Radeon RX 6700 XT', slug: 'radeon-rx-6700-xt', manufacturer: 'AMD', vramGB: 12, releaseYear: 2021, performanceRank: 70 },
];

const cpus = [
  { name: 'Intel Core i5-2500K', slug: 'intel-core-i5-2500k', manufacturer: 'Intel', cores: 4, threads: 4, releaseYear: 2011, performanceRank: 260 },
  { name: 'Intel Core i5-6600K', slug: 'intel-core-i5-6600k', manufacturer: 'Intel', cores: 4, threads: 4, releaseYear: 2015, performanceRank: 210 },
  { name: 'Intel Core i5-8400', slug: 'intel-core-i5-8400', manufacturer: 'Intel', cores: 6, threads: 6, releaseYear: 2017, performanceRank: 165 },
  { name: 'Intel Core i5-9600K', slug: 'intel-core-i5-9600k', manufacturer: 'Intel', cores: 6, threads: 6, releaseYear: 2018, performanceRank: 145 },
  { name: 'Intel Core i5-10600K', slug: 'intel-core-i5-10600k', manufacturer: 'Intel', cores: 6, threads: 12, releaseYear: 2020, performanceRank: 115 },
  { name: 'Intel Core i7-8700K', slug: 'intel-core-i7-8700k', manufacturer: 'Intel', cores: 6, threads: 12, releaseYear: 2017, performanceRank: 130 },
  { name: 'Intel Core i7-12700K', slug: 'intel-core-i7-12700k', manufacturer: 'Intel', cores: 12, threads: 20, releaseYear: 2021, performanceRank: 45 },
  { name: 'AMD Ryzen 5 1600', slug: 'amd-ryzen-5-1600', manufacturer: 'AMD', cores: 6, threads: 12, releaseYear: 2017, performanceRank: 175 },
  { name: 'AMD Ryzen 5 3600', slug: 'amd-ryzen-5-3600', manufacturer: 'AMD', cores: 6, threads: 12, releaseYear: 2019, performanceRank: 120 },
  { name: 'AMD Ryzen 5 5600X', slug: 'amd-ryzen-5-5600x', manufacturer: 'AMD', cores: 6, threads: 12, releaseYear: 2020, performanceRank: 80 },
  { name: 'AMD Ryzen 7 3700X', slug: 'amd-ryzen-7-3700x', manufacturer: 'AMD', cores: 8, threads: 16, releaseYear: 2019, performanceRank: 105 },
  { name: 'AMD Ryzen 7 5800X', slug: 'amd-ryzen-7-5800x', manufacturer: 'AMD', cores: 8, threads: 16, releaseYear: 2020, performanceRank: 65 },
];

const games = [
  {
    name: 'Cyberpunk 2077',
    slug: 'cyberpunk-2077',
    releaseDate: '2020-12-10',
    developerName: 'CD Projekt Red',
    publisherName: 'CD Projekt',
    genres: ['RPG', 'Open World'],
    tags: ['single-player', 'ray tracing'],
    requirements: [
      { tier: RequirementTier.MINIMUM, cpu: 'intel-core-i5-3570k', cpuRaw: 'Intel Core i5-3570K / AMD FX-8310', gpu: 'geforce-gtx-970', gpuRaw: 'NVIDIA GeForce GTX 970 / Radeon RX 470', ramGB: 8, vramGB: 4 },
      { tier: RequirementTier.RECOMMENDED, cpu: 'intel-core-i7-4790', cpuRaw: 'Intel Core i7-4790 / AMD Ryzen 3 3200G', gpu: 'geforce-gtx-1060-6-gb', gpuRaw: 'NVIDIA GeForce GTX 1060 6GB / GTX 1660 Super / Radeon RX 590', ramGB: 12, vramGB: 6 },
    ],
  },
  {
    name: 'Elden Ring',
    slug: 'elden-ring',
    releaseDate: '2022-02-25',
    developerName: 'FromSoftware',
    publisherName: 'Bandai Namco Entertainment',
    genres: ['Action RPG'],
    tags: ['soulslike', 'open world'],
    requirements: [
      { tier: RequirementTier.MINIMUM, cpu: 'intel-core-i5-8400', cpuRaw: 'Intel Core i5-8400 / AMD Ryzen 3 3300X', gpu: 'geforce-gtx-1060-6-gb', gpuRaw: 'NVIDIA GeForce GTX 1060 3GB / AMD Radeon RX 580 4GB', ramGB: 12, vramGB: 3 },
      { tier: RequirementTier.RECOMMENDED, cpu: 'intel-core-i7-8700k', cpuRaw: 'Intel Core i7-8700K / AMD Ryzen 5 3600X', gpu: 'geforce-gtx-1070', gpuRaw: 'NVIDIA GeForce GTX 1070 8GB / AMD Radeon RX Vega 56 8GB', ramGB: 16, vramGB: 8 },
    ],
  },
  {
    name: 'Baldur\'s Gate 3',
    slug: 'baldurs-gate-3',
    releaseDate: '2023-08-03',
    developerName: 'Larian Studios',
    publisherName: 'Larian Studios',
    genres: ['RPG', 'Strategy'],
    tags: ['party-based', 'turn-based'],
    requirements: [
      { tier: RequirementTier.MINIMUM, cpu: 'intel-core-i5-4690', cpuRaw: 'Intel Core i5 4690 / AMD FX 8350', gpu: 'geforce-gtx-970', gpuRaw: 'NVIDIA GTX 970 / RX 480', ramGB: 8, vramGB: 4 },
      { tier: RequirementTier.RECOMMENDED, cpu: 'intel-core-i7-8700k', cpuRaw: 'Intel Core i7 8700K / AMD Ryzen 5 3600', gpu: 'geforce-rtx-2060', gpuRaw: 'NVIDIA RTX 2060 Super / RX 5700 XT', ramGB: 16, vramGB: 8 },
    ],
  },
  {
    name: 'Starfield',
    slug: 'starfield',
    releaseDate: '2023-09-06',
    developerName: 'Bethesda Game Studios',
    publisherName: 'Bethesda Softworks',
    genres: ['RPG', 'Open World'],
    tags: ['space', 'single-player'],
    requirements: [
      { tier: RequirementTier.MINIMUM, cpu: 'amd-ryzen-5-2600x', cpuRaw: 'AMD Ryzen 5 2600X / Intel Core i7-6800K', gpu: 'radeon-rx-5700', gpuRaw: 'AMD Radeon RX 5700 / NVIDIA GeForce 1070 Ti', ramGB: 16, vramGB: 8 },
      { tier: RequirementTier.RECOMMENDED, cpu: 'amd-ryzen-5-3600', cpuRaw: 'AMD Ryzen 5 3600X / Intel i5-10600K', gpu: 'radeon-rx-6800-xt', gpuRaw: 'AMD Radeon RX 6800 XT / NVIDIA RTX 2080', ramGB: 16, vramGB: 8 },
    ],
  },
  {
    name: 'Hogwarts Legacy',
    slug: 'hogwarts-legacy',
    releaseDate: '2023-02-10',
    developerName: 'Avalanche Software',
    publisherName: 'Warner Bros. Games',
    genres: ['Action RPG'],
    tags: ['fantasy', 'open world'],
    requirements: [
      { tier: RequirementTier.MINIMUM, cpu: 'intel-core-i5-6600', cpuRaw: 'Intel Core i5-6600 / AMD Ryzen 5 1400', gpu: 'geforce-gtx-960', gpuRaw: 'NVIDIA GeForce GTX 960 4GB / AMD Radeon RX 470 4GB', ramGB: 16, vramGB: 4 },
      { tier: RequirementTier.RECOMMENDED, cpu: 'intel-core-i7-8700k', cpuRaw: 'Intel Core i7-8700 / AMD Ryzen 5 3600', gpu: 'geforce-gtx-1080-ti', gpuRaw: 'NVIDIA GeForce GTX 1080 Ti / AMD Radeon RX 5700 XT', ramGB: 16, vramGB: 8 },
    ],
  },
  {
    name: 'Red Dead Redemption 2',
    slug: 'red-dead-redemption-2',
    releaseDate: '2019-11-05',
    developerName: 'Rockstar Games',
    publisherName: 'Rockstar Games',
    genres: ['Action Adventure', 'Open World'],
    tags: ['western', 'single-player'],
    requirements: [
      { tier: RequirementTier.MINIMUM, cpu: 'intel-core-i5-2500k', cpuRaw: 'Intel Core i5-2500K / AMD FX-6300', gpu: 'geforce-gtx-770', gpuRaw: 'NVIDIA GeForce GTX 770 2GB / AMD Radeon R9 280 3GB', ramGB: 8, vramGB: 2 },
      { tier: RequirementTier.RECOMMENDED, cpu: 'intel-core-i7-4770k', cpuRaw: 'Intel Core i7-4770K / AMD Ryzen 5 1500X', gpu: 'geforce-gtx-1060-6-gb', gpuRaw: 'NVIDIA GeForce GTX 1060 6GB / AMD Radeon RX 480 4GB', ramGB: 12, vramGB: 4 },
    ],
  },
  {
    name: 'Counter-Strike 2',
    slug: 'counter-strike-2',
    releaseDate: '2023-09-27',
    developerName: 'Valve',
    publisherName: 'Valve',
    genres: ['Shooter'],
    tags: ['competitive', 'multiplayer'],
    requirements: [
      { tier: RequirementTier.MINIMUM, cpu: 'intel-core-i5-750', cpuRaw: '4 hardware CPU threads', gpu: 'geforce-gtx-1060-6-gb', gpuRaw: 'Video card must be 1GB or more and DirectX 11-compatible', ramGB: 8, vramGB: 1 },
      { tier: RequirementTier.RECOMMENDED, cpu: 'amd-ryzen-5-3600', cpuRaw: 'Modern 6-core CPU', gpu: 'geforce-rtx-3060-12-gb', gpuRaw: 'Modern DirectX 11 GPU for high refresh play', ramGB: 16, vramGB: 6 },
    ],
  },
  {
    name: 'Fortnite',
    slug: 'fortnite',
    releaseDate: '2017-07-21',
    developerName: 'Epic Games',
    publisherName: 'Epic Games',
    genres: ['Battle Royale', 'Shooter'],
    tags: ['multiplayer', 'free-to-play'],
    requirements: [
      { tier: RequirementTier.MINIMUM, cpu: 'intel-core-i5-2500k', cpuRaw: 'Core i3-3225 3.3 GHz', gpu: 'intel-hd-4000', gpuRaw: 'Intel HD 4000 / AMD Radeon Vega 8', ramGB: 8, vramGB: 1 },
      { tier: RequirementTier.RECOMMENDED, cpu: 'amd-ryzen-5-3600', cpuRaw: 'Core i5-7300U 3.5 GHz / AMD Ryzen 3 3300U', gpu: 'geforce-gtx-960', gpuRaw: 'NVIDIA GTX 960 / AMD R9 280', ramGB: 16, vramGB: 2 },
    ],
  },
];

async function main() {
  const source = await prisma.benchmarkSource.upsert({
    where: { slug: 'curated-starter-dataset' },
    update: {
      name: 'Curated Starter Dataset',
      type: BenchmarkSourceType.MANUAL,
      notes: 'Hand-entered starter records used to bootstrap local development.',
    },
    create: {
      name: 'Curated Starter Dataset',
      slug: 'curated-starter-dataset',
      type: BenchmarkSourceType.MANUAL,
      reliabilityWeight: 0.7,
      notes: 'Hand-entered starter records used to bootstrap local development.',
    },
  });

  for (const gpu of gpus) {
    await prisma.gpu.upsert({
      where: { slug: gpu.slug },
      update: gpu,
      create: gpu,
    });
  }

  for (const cpu of cpus) {
    await prisma.cpu.upsert({
      where: { slug: cpu.slug },
      update: cpu,
      create: cpu,
    });
  }

  for (const game of games) {
    const savedGame = await prisma.game.upsert({
      where: { slug: game.slug },
      update: {
        name: game.name,
        releaseDate: new Date(game.releaseDate),
        developerName: game.developerName,
        publisherName: game.publisherName,
        genres: game.genres,
        tags: game.tags,
        rawMetadata: { source: source.slug },
      },
      create: {
        name: game.name,
        slug: game.slug,
        releaseDate: new Date(game.releaseDate),
        developerName: game.developerName,
        publisherName: game.publisherName,
        genres: game.genres,
        tags: game.tags,
        rawMetadata: { source: source.slug },
      },
    });

    await prisma.gameRequirement.deleteMany({
      where: {
        gameId: savedGame.id,
        sourceId: source.id,
      },
    });

    for (const requirement of game.requirements) {
      const [cpu, gpu] = await Promise.all([
        prisma.cpu.findUnique({ where: { slug: requirement.cpu } }),
        prisma.gpu.findUnique({ where: { slug: requirement.gpu } }),
      ]);

      await prisma.gameRequirement.create({
        data: {
          gameId: savedGame.id,
          sourceId: source.id,
          tier: requirement.tier,
          cpuId: cpu?.id,
          gpuId: gpu?.id,
          rawCpuName: requirement.cpuRaw,
          rawGpuName: requirement.gpuRaw,
          ramGB: requirement.ramGB,
          vramGB: requirement.vramGB,
          capturedAt: new Date(),
          rawPayload: requirement,
        },
      });
    }
  }

  console.log(`Seeded ${gpus.length} GPUs, ${cpus.length} CPUs, and ${games.length} games.`);
}

main()
  .catch((error) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
