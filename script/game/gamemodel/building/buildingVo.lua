buildingVo={}
function buildingVo:new(id)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.id=id
    nc.status=-1  --建筑状态 -2:未开放(功能开关) -1:未解锁(等级未达到) 0:可建造 1:正常 2:升级 
    nc.level=0
    nc.upgradePercent=0
    nc.type=homeCfg:getTypeById(id)
    nc.lastStatus=-1 -- 此值每次更新数据都会被重置，然后进行初始化后与status一样，无效变量，不要使用
    nc.sortId=-1
    return nc
end


function buildingVo:initWithData(type,level,status)
    self.type=type
    self.level=level
    self.status=status
    self.lastStatus=status
end

function buildingVo:setSortId(sortId)
    self.sortId = sortId
end

function buildingVo:getId()
    return self.id
end

function buildingVo:getType()
    local bRet = self.type
    if self.type == 4 and self:getStatus() < 1 then
        bRet = -1
    end
    return bRet
end

function buildingVo:getLevel()
    return self.level
end

-- 获取建造类型 1:资源内矿 2:可建造的功能建筑 3:不可建造的功能建筑
function buildingVo:getBuildType()
    if self:getId() >= 16 and self:getId() <=100 then
        return 1
    else
        return 2
    end
end

-- 不要使用
function buildingVo:setLastStatus(value)
    self.lastStatus = value
end

-- 不要使用
function buildingVo:getLastStatus()
    return self.lastStatus
end

function buildingVo:setStatus(value)
    self:setLastStatus(self.status)
    self.status = value
end

function buildingVo:getStatus()
    
    local status = self.status
    local needLv = nil
    
    if hcgcVoApi and hcgcVoApi:isTaskIngByType_makeTank(self:getId()) then
        status=-1
    end

    if self:getId() == 7 then -- 军团建筑 逻辑在buildingVoApi内处理
        if status == 0 then
            status = 1
        else
            status = -1
        end
    end

    if self:getId() == 8 then -- 异星科技
        if base.alien ~= 1 then
            status = -2
        elseif playerVoApi:getPlayerLevel() < base.alienTechOpenLv then
            status = -1
            needLv = base.alienTechOpenLv
        else
            status = 1
        end
    end

    if self:getId() == 9 then -- 军事学院 将领
        if base.heroSwitch == 1 then
            status = 1
        else
            status = -2
        end
    end

    if self:getId() == 14 then -- 作战中心 逻辑在buildingVoApi内处理
        status = 1
    end

    if self:getId() == 15 then -- 地库 特战系战舰库 逻辑在buildingVoApi内处理
        if buildingVoApi:checkDiKuOpen()==true then
            status = 1
        else
            status = -2
        end
    end

    if self:getId() == 101 then -- 配件
        if base.ifAccessoryOpen ~= 1 then
            status = -2
        elseif playerVoApi:getPlayerLevel() < 8 then
            status = -1
            needLv = 8
        else
            status = 1
        end
    end

    if self:getId() == 102 then -- 远洋中心
        local permitLevel = serverWarPersonalCfg and serverWarPersonalCfg.buildingOpenLevel or 30
        if base.oceanCenterSwitch ~= 1 then
            status = -2
        elseif playerVoApi:getPlayerLevel() < permitLevel then
            status = -1
            needLv = permitLevel
        else
            status = 1
        end
    end

    if self:getId() == 103 then -- 超级装备
        local permitLevel = superEquipVoApi:getPermitLevel() or 25
        if base.superEquipSwitch ~= 1 then
            status = -2
        elseif tonumber(playerVoApi:getPlayerLevel()) < permitLevel then
            status = -1
            needLv = permitLevel
        else
            status = 1
        end
    end

    if self:getId() == 104 then -- 异星武器
        if base.alienWeaponSwitch ~= 1 then
            status = -2
        elseif playerVoApi:getPlayerLevel() < alienWeaponCfg.funcOpenLv then
            status = -1
            needLv = alienWeaponCfg.funcOpenLv
        else
            status = 1
        end
    end

    if self:getId() == 105 then -- 装甲矩阵
        if base.armor ~= 1 then
            status = -2
        elseif playerVoApi:getPlayerLevel() < armorMatrixVoApi:getPermitLevel() then
            status = -1
            needLv = armorMatrixVoApi:getPermitLevel()
        else
            status = 1
        end
    end

    if self:getId() == 106 and status ~= 2 then -- 飞机场
        if base.plane ~= 1 then
            status = -2
        elseif tonumber(playerVoApi:getPlayerLevel()) < tonumber(planeVoApi:getOpenLevel()) then
            status = -1
            needLv = tonumber(planeVoApi:getOpenLevel())
        else
            status = 1
        end
    end

    if self:getId() == 107 then -- 超时空补给舰
        if base.tenderSwitch ~= 1 then
            status = -2
        elseif tonumber(playerVoApi:getPlayerLevel()) < tonumber(tenderVoApi:getPermitLevel()) then
            status = -1
            needLv = tonumber(tenderVoApi:getPermitLevel())
        else
            status = 1
        end
    end

    if self:getId() == 108 then -- 战争塑像
        if base.warStatueSwitch ~= 1 then
            status = -2
        elseif tonumber(playerVoApi:getPlayerLevel()) < statueCfg.opneLevel then
            status = -1
            needLv = statueCfg.opneLevel
        else
            status = 1
        end    end

    if self:getId() == 109 then -- 大洋牛仔
        if base.boatSkinSwitch ~= 1 then
            status = -2
        elseif tonumber(playerVoApi:getPlayerLevel()) < boatSkinCfg.main.unlocklevel then
            status = -1
            needLv = boatSkinCfg.main.unlocklevel
        else
            status = 1
        end    end

    if self:getId() == 110 then -- 战争指挥部
        if base.warDirectorSwitch ~= 1 then
            status = -2
        elseif tonumber(playerVoApi:getPlayerLevel()) < warDirectorVoApi:getOpenLevel() then
            status = -1
            needLv = warDirectorVoApi:getOpenLevel()
        else
            status = 1
        end
    end

    if self:getId() == 111 then -- AI部队
        if base.AITroopsSwitch ~= 1 then
            status = -2
        elseif tonumber(playerVoApi:getPlayerLevel()) < tonumber(AITroopsFleetVoApi:getOpenLevel()) then
            status = -1
            needLv = tonumber(AITroopsFleetVoApi:getOpenLevel())
        else
            status = 1
        end
    end

    if self:getId() == 112 and status ~= 2 then -- 精锐训练基地
        if base.eliteShipSwitch ~= 1 then
            status = -2
        elseif tonumber(playerVoApi:getPlayerLevel()) < eliteShipVoApi:getOpenLevel() then
            status = -1
            needLv = eliteShipVoApi:getOpenLevel()
        else
            status = 1
        end
    end

    if self:getId() == 113 then -- 塔防
        if base.towerDefence ~= 1 then
            status = -2
        else
            status = 1
        end
    end

    if self:getId() == 114 then -- 平台战纪念碑
        if base.platWarMemorySwitch ~= 1 then
            status = -2
        else
            status = 1
        end
    end

    if self:getId() == 115 then -- 火线补给
        if base.supplyShop ~= 1 then
            status = -2
        else
            status = 1
        end
    end

    if self:getId() == 116 then -- 战争飞艇
        if G_checkSwitchOpen("warAirShip") == false then -- 开关没开
            status = -2
        elseif tonumber(playerVoApi:getPlayerLevel()) < tonumber(airshipCfg.showLv) then -- 等级不够
            status = -1
            needLv = tonumber(warAirShipVoApi:getCfg("showLv"))
        else
            status = 1
        end
    end

    if self:getId() == 117 then -- 军阵
        local openLv = armyFormationVoApi:getOpenLevel()
        if G_checkSwitchOpen("armyFormationSwitch") == false then
            status = -2
        elseif tonumber(playerVoApi:getPlayerLevel()) < openLv then
            status = -1
            needLv = openLv
        else
            status = 1
        end
    end

    if self:getId() == 118 then -- 卫星情报站
        if infoStationVoApi:isOpen()==false then
            status = -2
        elseif tonumber(playerVoApi:getPlayerLevel()) < infoStationCfg.openLv then
            status = -1
            needLv = infoStationCfg.openLv
        else
            status = 1
        end
    end

    if self:getId() == 120 then -- 军旅宿舍
        if dormitoryVoApi:isOpen()==false or dormitoryCfg.levelLimit1 > tonumber(playerVoApi:getPlayerLevel()) then
            status = -2
        elseif tonumber(playerVoApi:getPlayerLevel()) > dormitoryCfg.levelLimit1 and tonumber(playerVoApi:getPlayerLevel()) < dormitoryCfg.levelLimit2 then
            status = -1
            needLv = dormitoryCfg.levelLimit2
        else
            status = 1
        end
    end

    if self:getId() == 121 then -- 战争传记
        local openSysLv = warTaleVoApi:getCfg().lv
        if warTaleVoApi:checkSwitchOpen()==false then
            status = -1
        elseif openSysLv > tonumber(playerVoApi:getPlayerLevel()) then
            status = -1
            needLv = openSysLv
        else
            status = 1
        end
    end

    if self:getId() == 122 then -- 灭世机甲
        local openSysLv = mechaVoApi:getOpenLv()
        if mechaVoApi:checkSwitch()==false then
            status = -1
        elseif openSysLv > tonumber(playerVoApi:getPlayerLevel()) then
            status = -1
            needLv = openSysLv
        else
            status = 1
        end
    end

    if self:getId() == 123 then -- 灭世机甲
        local showBuildLv = warTechVoApi:getShowBuildLevel()
        if warTechVoApi:checkSwitchOpen()==false then
            status = -1
        elseif showBuildLv > tonumber(playerVoApi:getPlayerLevel()) then
            status = -2
            needLv = showBuildLv
        else
            status = 1
        end
    end

    if self:getId() == 124 then -- 战略中心
        local showBuildLv = strategyCenterVoApi:getShowBuildLevel()
        if strategyCenterVoApi:checkSwitchOpen()==false then
            status = -1
        elseif showBuildLv > tonumber(playerVoApi:getPlayerLevel()) then
            status = -2
            needLv = showBuildLv
        else
            status = 1
        end
    end

    if self:getId() == 125 then -- 舰队编制
        local showBuildLv = shipFormationVoApi:getShowBuildLevel()
        if shipFormationVoApi:checkSwitchOpen()==false then
            status = -1
        elseif showBuildLv > tonumber(playerVoApi:getPlayerLevel()) then
            status = -2
            needLv = showBuildLv
        else
            status = 1
        end
    end

    if self:getId() == 126 then -- 海神雕像
        local showBuildLv = poseidonVoApi:getShowBuildLevel()
        if poseidonVoApi:checkSwitchOpen()==false then
            status = -1
        elseif showBuildLv > tonumber(playerVoApi:getPlayerLevel()) then
            status = -2
            needLv = showBuildLv
        else
            status = 1
        end
    end

    if self:getId() == 127 then -- 深海秘宝
        local showBuildLv = relicVoApi:getBuildShowLv()
        if G_checkSwitchOpen("relicSwitch")==false then
            status = -2
        elseif showBuildLv > tonumber(playerVoApi:getPlayerLevel()) then
            status = -1
            needLv = showBuildLv
        else
            status = 1
        end
    end

    if self:getId() == 128 then -- 船务制造厂
        local showBuildLv = relicVoApi:getBuildShowLv()
        if dockRefitVoApi:checkSwitch()==false then
            status = -2
        elseif showBuildLv > tonumber(playerVoApi:getPlayerLevel()) then
            status = -1
            needLv = showBuildLv
        else
            status = 1
        end
    end

    if self:getId() == 129 then -- 战地孤岛
        local showBuildLv = warLandVoApi:getBuildShowLv()
        if warLandVoApi:checkOpen()==false then
            status = -2
        elseif showBuildLv > tonumber(playerVoApi:getPlayerLevel()) then
            status = -1
            needLv = showBuildLv
        else
            status = 1
        end
    end
    
    return status, needLv
end