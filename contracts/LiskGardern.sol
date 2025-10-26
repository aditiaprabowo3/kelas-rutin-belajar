// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

contract LiskGarden {

    // ============================================
    // BAGIAN 1: ENUM & STRUCT
    // ============================================
    // TODO 1.1: Buat enum GrowthStage dengan 4 nilai:
    // SEED, SPROUT, GROWING, BLOOMING
    // Hint: enum GrowthStage { SEED, SPROUT, GROWING, BLOOMING }
    enum GrowthStage {
        SEED,      // 0
        SPROUT,    // 1
        GROWING,   // 2
        BLOOMING   // 3
    }

    GrowthStage public currentStage;

    // ============================================
    // CONSTRUCTOR #1 (untuk contoh awal)
    // ============================================
    constructor() {
        currentStage = GrowthStage.SEED;
        owner = msg.sender;
    }

    function grow() public {
        if (currentStage == GrowthStage.SEED) {
            currentStage = GrowthStage.SPROUT;
        }
        else if (currentStage == GrowthStage.SPROUT) {
            currentStage = GrowthStage.GROWING;
        }
        else if (currentStage == GrowthStage.GROWING) {
            currentStage = GrowthStage.BLOOMING;
        }
    }

    // TODO 1.2: Buat struct Plant dengan 8 fields:
    // - uint256 id
    // - address owner
    // - GrowthStage stage
    // - uint256 plantedDate
    // - uint256 lastWatered
    // - uint8 waterLevel
    // - bool exists
    // - bool isDead
    struct Plant {
        uint256 id;
        address owner;
        GrowthStage stage;
        uint256 plantedDate;
        uint256 lastWatered;
        uint8 waterLevel;
        bool exists;
        bool isDead;
    }

    Plant public myPlant;

    function initMyPlant() public {
        myPlant = Plant({
            id: 1,
            owner: msg.sender,
            stage: GrowthStage.SEED,
            plantedDate: block.timestamp,
            lastWatered: block.timestamp,
            waterLevel: 100,
            exists: true,
            isDead: false
        });
    }

    function water() public {
        myPlant.waterLevel = 100;
    }

    function growMyPlant() public {
        if (myPlant.stage == GrowthStage.SEED) {
            myPlant.stage = GrowthStage.SPROUT;
        }
    }

    // ============================================
    // BAGIAN 2: STATE VARIABLES
    // ============================================
    // TODO 2.1: Mapping plantId ke Plant
    // Hint: mapping(uint256 => Plant) public plants;
    mapping(uint256 => Plant) public plants;

    function addPlant(uint256 _plantId) public {
        // Perbaikan: mapping tidak bisa diset dengan angka langsung
        plants[_plantId] = Plant({
            id: _plantId,
            owner: msg.sender,
            stage: GrowthStage.SEED,
            plantedDate: block.timestamp,
            lastWatered: block.timestamp,
            waterLevel: 100,
            exists: true,
            isDead: false
        });
    }

    // TODO 2.2: Mapping address ke array plantId (track tanaman user)
    // Hint: mapping(address => uint256[]) public userPlants;
    mapping(address => uint256[]) public userPlants;

    // TODO 2.3: Counter untuk ID tanaman baru
    // Hint: uint256 public plantCounter;
    uint256 public plantCounter;

    // TODO 2.4: Address owner contract
    // Hint: address public owner;
    address public owner;

    // ============================================
    // BAGIAN 3: CONSTANTS (Game Parameters)
    // ============================================
    // TODO 3.1: Harga tanam = 0.001 ether
    // Hint: uint256 public constant PLANT_PRICE = 0.001 ether;
    uint256 public constant PLANT_PRICE = 0.001 ether;

    // TODO 3.2: Reward panen = 0.003 ether
    uint256 public constant REWARD_PANEN = 0.003 ether;

    // TODO 3.3: Durasi per stage = 1 menit
    // Hint: uint256 public constant STAGE_DURATION = 1 minutes;
    uint256 public constant STAGE_DURATION = 1 minutes;

    // TODO 3.4: Waktu deplesi air = 30 detik
    uint256 public constant WATER_DEPLETION_TIME = 30 seconds;

    // TODO 3.5: Rate deplesi = 2 (2% setiap interval)
    // Hint: uint8 public constant WATER_DEPLETION_RATE = 2;
    uint8 public constant WATER_DEPLETION_RATE = 2;

    // ============================================
    // BAGIAN 4: EVENTS
    // ============================================
    // TODO 4.1: Event PlantSeeded(address indexed owner, uint256 indexed plantId)
    event PlantSeeded(address indexed owner, uint256 indexed plantId);

    // TODO 4.2: Event PlantWatered(uint256 indexed plantId, uint8 newWaterLevel)
    event PlantWatered(uint256 indexed plantId, uint8 newWaterLevel);

    // TODO 4.3: Event PlantHarvested(uint256 indexed plantId, address indexed owner, uint256 reward)
    event PlantHarvested(uint256 indexed plantId ,address indexed owner, uint256 reward);

    // TODO 4.4: Event StageAdvanced(uint256 indexed plantId, GrowthStage newStage)
    event StageAdvanced(uint256 indexed plantId, GrowthStage newStage);

    // TODO 4.5: Event PlantDied(uint256 indexed plantId)
    event PlantDied(uint256 indexed plantId);

    // ============================================
    // BAGIAN 5: CONSTRUCTOR
    // ============================================
    // TODO 5: Set owner = msg.sender
    // (Sudah di constructor atas)

    // ============================================
    // BAGIAN 6: PLANT SEED (Fungsi Utama #1)
    // ============================================
    function plantSeed() external payable returns (uint256) {
        // TODO: Implement fungsi ini
        // Hint: Lihat spesifikasi di atas!
        require(msg.value >= PLANT_PRICE, "Bayar minimal 0.001 ETH");

        plantCounter++;
        uint256 plantId = plantCounter;

        Plant memory newPlant = Plant({
            id: plantId,
            owner: msg.sender,
            stage: GrowthStage.SEED,
            plantedDate: block.timestamp,
            lastWatered: block.timestamp,
            waterLevel: 100,
            exists: true,
            isDead: false
        });

        plants[plantId] = newPlant;
        userPlants[msg.sender].push(plantId);

        emit PlantSeeded(msg.sender, plantId);

        return plantId;
    }

    // ============================================
    // BAGIAN 7: WATER SYSTEM (3 Fungsi)
    // ============================================

    function calculateWaterLevel(uint256 plantId) public view returns (uint8) {
        // TODO: Implement
        Plant storage plant = plants[plantId];

        if(!plant.exists || plant.isDead) {
            return 0;
        }

        uint256 timeSinceWatered = block.timestamp - plant.lastWatered;
        uint256 depletionIntervals = timeSinceWatered / WATER_DEPLETION_TIME;
        uint256 waterLost = depletionIntervals * WATER_DEPLETION_RATE;

        if (waterLost >= plant.waterLevel) {
            return 0;
        }

        return uint8(plant.waterLevel - waterLost);
    }

    function updateWaterLevel(uint256 plantId) internal {
        // TODO: Implement
        Plant storage plant = plants[plantId];

        uint8 currentWater = calculateWaterLevel(plantId);

        plant.waterLevel = currentWater;

        if(currentWater == 0 && !plant.isDead) {
            plant.isDead = true;
            emit PlantDied(plantId);
        }
    }

    function waterPlant(uint256 plantId) external {
        // TODO: Implement
        Plant storage plant = plants[plantId];

        require(plant.exists, "Tanaman tidak ada");
        require(plant.owner == msg.sender, "Bukan pemilik tanaman");
        require(!plant.isDead, "Tanaman sudah mati");

        plant.waterLevel = 100;
        plant.lastWatered = block.timestamp;

        emit PlantWatered(plantId, plant.waterLevel);
        updatePlantStage(plantId);
    }

    // ============================================
    // BAGIAN 8: STAGE & HARVEST (2 Fungsi)
    // ============================================

    function updatePlantStage(uint256 plantId) public {
        // TODO: Implement
        Plant storage plant = plants[plantId];

        updateWaterLevel(plantId);

        if (plant.isDead) {
            return;
        }

        uint256 timeSincePlanted = block.timestamp - plant.plantedDate;

        GrowthStage oldStage = plant.stage;
        
        if(timeSincePlanted >= 3 * STAGE_DURATION) {
            plant.stage = GrowthStage.BLOOMING;
        } else if (timeSincePlanted >= 2 * STAGE_DURATION) {
            plant.stage = GrowthStage.GROWING;
        } else if (timeSincePlanted >= 1 * STAGE_DURATION) {
            plant.stage = GrowthStage.SPROUT;
        }

        if (plant.stage != oldStage) {
            emit StageAdvanced(plantId, plant.stage);
        }
    }

    function harvestPlant(uint256 plantId) external {
        // TODO: Implement
        Plant storage plant = plants[plantId];

        require(plant.exists, "Tidak ada tanaman");
        require(plant.owner == msg.sender, "Bukan pemilik tanaman");
        require(!plant.isDead, "Tanaman sudah mati");

        updatePlantStage(plantId);
        require(plant.stage == GrowthStage.BLOOMING, "Tanaman belum berbunga");

        plant.exists = false;

        emit PlantHarvested(plantId, msg.sender, REWARD_PANEN);

        (bool success, ) = payable(msg.sender).call{value: REWARD_PANEN}("");
        require(success, "Transfer gagal");
    }

    // ============================================
    // HELPER FUNCTIONS (Sudah Lengkap)
    // ============================================

    function getPlant(uint256 plantId) external view returns (Plant memory) {
        Plant memory plant = plants[plantId];
        plant.waterLevel = calculateWaterLevel(plantId);
        return plant;
    }

    function getUserPlants(address user) external view returns (uint256[] memory) {
        return userPlants[user];
    }

    function withdraw() external {
        require(msg.sender == owner, "Bukan owner");
        (bool success, ) = owner.call{value: address(this).balance}("");
        require(success, "Transfer gagal");
    }

    receive() external payable {}
}