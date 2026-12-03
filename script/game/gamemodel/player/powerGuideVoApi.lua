powerGuideVoApi={
    fcRank = nil,--战斗力排名
    bestHeroTb=nil,--当天打开页面计算战力最大的6个将领
    bestTankTb = nil,
    classTb = nil,--大类集合
    classDataTb = nil,
    CLASS_player = 1,
    CLASS_armor = 2,
    CLASS_accessory = 3,
    CLASS_hero = 4,
    CLASS_alienweapon = 5,
    CLASS_alientech = 6,
    CLASS_superequip = 7,
    CLASS_plane = 8,
    CLASS_tender = 9,
    CLASS_medal = 10,
    CLASS_alienArms = 11,
    CLASS_tactical=12,
    CLASS_ai=13,
    CLASS_eliteShip=14, -- 精英战舰
    CLASS_armyUniform=15, -- 军装
    CLASS_coordination=16, -- 协同指挥
    CLASS_mecha=17, -- 灭世机甲
    CLASS_strategy=18, -- 战略中心
    CLASS_dockRefit=19, -- 船坞改造厂
    CLASS_shipformation=20, -- 舰队编制
    CLASS_shipArc=21, -- 战舰档案
    CLASS_spy=22, -- 间谍
}

--每次重新打开战力引导页面时下面的数据要刷新
function powerGuideVoApi:clear()
    self.bestHeroTb = nil
    self.bestTankTb = nil
    self.classTb = nil
    self.classDataTb = nil
end

function powerGuideVoApi:setFcRank(rank)
    self.fcRank = rank
end

function powerGuideVoApi:getFcRank()
    if self.fcRank then
        return self.fcRank
    end
    return 0
end

function powerGuideVoApi:getClassTb()
    self.classTb = {}--1accessory 2equip 3armor 4alien
    local playerLv=playerVoApi:getPlayerLevel()
    --角色
    table.insert(self.classTb,powerGuideVoApi.CLASS_player)
    --海兵军营
    if base.armor == 1 and armorMatrixVoApi then
        local limitLv = armorMatrixVoApi:getPermitLevel()
        if limitLv and playerLv>= limitLv then
            table.insert(self.classTb,powerGuideVoApi.CLASS_armor)
        end
    end
    --配件
    if base.ifAccessoryOpen==1 and playerLv >=8 then
        table.insert(self.classTb,powerGuideVoApi.CLASS_accessory)
    end
    --将领
    if base.heroSwitch==1 and playerLv >=20 then
        table.insert(self.classTb,powerGuideVoApi.CLASS_hero)
    end
    --异星武器
    if base.alienWeaponSwitch==1 and playerLv>=alienWeaponCfg.funcOpenLv then
        table.insert(self.classTb,powerGuideVoApi.CLASS_alienweapon)
    end

    --异星科技
    if base.alien==1 and base.richMineOpen==1 and playerLv>=alienTechCfg.openlevel then
        table.insert(self.classTb,powerGuideVoApi.CLASS_alientech)
    end
    --超级装备
    if base.superEquipSwitch==1 and G_getBHVersion()~=2 then
        local permitLevel = superEquipVoApi:getPermitLevel()
        if permitLevel and playerLv>=permitLevel then
            table.insert(self.classTb,powerGuideVoApi.CLASS_superequip)
        end
    end
    -- 飞机
    if base.plane==1 and playerLv>=planeVoApi:getOpenLevel() then
        table.insert(self.classTb,powerGuideVoApi.CLASS_plane)
    end
    -- 补给舰
    if tenderVoApi:tenderIsOpen()==true then
        table.insert(self.classTb,powerGuideVoApi.CLASS_tender)
    end
    if medalVoApi:isOpenMedal() == 1 then
        table.insert(self.classTb,powerGuideVoApi.CLASS_medal)
    end
    -- 异星战略
    if alienArmsVoApi:isOpen()==true then
        table.insert(self.classTb,powerGuideVoApi.CLASS_alienArms)
    end
    if tacticalVoApi:isShow() == 1 then
        table.insert(self.classTb,powerGuideVoApi.CLASS_tactical)
    end

    if AITroopsFleetVoApi:isOpen() == 1 then
        table.insert(self.classTb,powerGuideVoApi.CLASS_ai)
    end

    if eliteShipVoApi:isOpen() == true then
        table.insert(self.classTb,powerGuideVoApi.CLASS_eliteShip)
    end

    if armyUniformVoApi:checkOpen() == true then
        table.insert(self.classTb,powerGuideVoApi.CLASS_armyUniform)
    end

    -- 协同指挥
    if coordinationCommandVoApi:checkSwitchOpen(false) == true then
        table.insert(self.classTb,powerGuideVoApi.CLASS_coordination)
    end

    if mechaVoApi:checkOpen() == true then
        table.insert(self.classTb,powerGuideVoApi.CLASS_mecha)
    end

    if strategyCenterVoApi:isOpen() == true then
        if playerLv >= strategyCenterVoApi:getOpenLv() then
            table.insert(self.classTb,powerGuideVoApi.CLASS_strategy)
        end
    end

    if dockRefitVoApi:checkOpen() == true then
        table.insert(self.classTb,powerGuideVoApi.CLASS_dockRefit)
    end

    if shipFormationVoApi:isOpen2() == true then
        table.insert(self.classTb,powerGuideVoApi.CLASS_shipformation)
    end

    if shipArcVoApi:checkSysOpen() == true then
        table.insert(self.classTb,powerGuideVoApi.CLASS_shipArc)
    end

    if spyVoApi:isOpen() == true then
        table.insert(self.classTb,powerGuideVoApi.CLASS_spy)
    end

    return self.classTb
end

function powerGuideVoApi:getMinUpgradeAccessory()
    local minLv=playerVoApi:getMaxLvByKey("roleMaxLevel")
    local minQuality=accessoryCfg.maxQuality+1
    local minVo
    for i=1,4 do
        for j=1,accessoryCfg.unLockPart do
            local aVo=accessoryVoApi:getAccessoryByPart(i,j)
            if(aVo~=nil)then
                if(aVo.lv<minLv)then
                    minLv=aVo.lv
                    minQuality=tonumber(aVo:getConfigData("quality"))
                    minVo=aVo
                elseif(aVo.lv==minLv)then
                    local quality=tonumber(aVo:getConfigData("quality"))
                    if(quality<minQuality)then
                        minLv=aVo.lv
                        minQuality=quality
                        minVo=aVo
                    end
                end
            end
        end
    end
    return minVo
end

function powerGuideVoApi:getAccessoryTotalLv()
    local total=0
    for i=1,4 do
        for j=1,accessoryCfg.unLockPart do
            local aVo=accessoryVoApi:getAccessoryByPart(i,j)
            if(aVo~=nil)then
                total=total+aVo.lv
            end
        end
    end
    return total
end

--获得已装配配件的精炼强度之和
function powerGuideVoApi:getAccessoryTotalSuccinct()
    local total=0
    local percent = 0
    local num = 0--未达到最大精炼强度的已装配配件数量

    local gsMaxAdd--精炼上限
    local succinctLv = accessoryVoApi:getSuccinct_level()
    local purpleGsMax = math.floor((succinctCfg.attLifeLimit[succinctLv])*800+(succinctCfg.arpArmorLimit[succinctLv])*20)
    local orangeGsMax = math.floor((succinctCfg.attLifeLimit[succinctLv] * 2)*800+(succinctCfg.arpArmorLimit[succinctLv] * 2)*20)
    if base.accessoryEvolutionSwitch==1 then
        gsMaxAdd = orangeGsMax
    else--配件突破开关没有打开的话，配件的最大品质是紫色，紫色品质的配件在精炼的时候精炼上限会打五折
        gsMaxAdd = purpleGsMax
    end

    local unLockPart = accessoryVoApi:getUnlockPartByLv(playerVoApi:getPlayerLevel())
    local maxSuccinct = unLockPart*gsMaxAdd*4
    

    local itemGs
    for i=1,4 do
        for j=1,unLockPart do
            local aVo=accessoryVoApi:getAccessoryByPart(i,j)
            if(aVo~=nil)then
                itemGs = aVo:getGsAdd()
                total=total+itemGs
                if itemGs < gsMaxAdd then
                    num = num + 1
                end
                local quality = aVo:getConfigData("quality")
                if quality == 3 then
                    maxSuccinct = maxSuccinct - gsMaxAdd + purpleGsMax
                end
            end
        end
    end

    if total > 0 and maxSuccinct > 0 then
        percent = total/maxSuccinct
    end
    if percent > 1 then
        percent = 1
    end

    return percent,num
end

function powerGuideVoApi:checkCanUpgrade()
    local result=false
    for i=1,4 do
        for j=1,accessoryCfg.unLockPart do
            local canUpgrade=accessoryVoApi:checkCanUpgrade(i,j)
            if(canUpgrade==0)then
                return canUpgrade
            elseif(canUpgrade==2)then
                result=canUpgrade
            end
        end
    end
    return result
end

function powerGuideVoApi:getMinSmeltAccessory()
    local maxQuality=accessoryVoApi:getMaxQuality()
    local minRank=accessoryVoApi:getSmeltMaxRank(maxQuality)
    -- local minRank=accessoryCfg.smeltMaxRank
    local minQuality=maxQuality+1
    local minVo
    for i=1,4 do
        for j=1,accessoryCfg.unLockPart do
            local aVo=accessoryVoApi:getAccessoryByPart(i,j)
            if(aVo~=nil)then
                if(aVo.rank<minRank)then
                    minRank=aVo.rank
                    minQuality=tonumber(aVo:getConfigData("quality"))
                    minVo=aVo
                elseif(aVo.rank==minRank)then
                    local quality=tonumber(aVo:getConfigData("quality"))
                    if(quality<minQuality)then
                        minRank=aVo.rank
                        minQuality=quality
                        minVo=aVo
                    end
                end
            end
        end
    end
    return minVo
end

function powerGuideVoApi:getAccessoryTotalRank()
    local total=0
    if base.ifAccessoryOpen~=1 then
        return total
    end
    for i=1,4 do
        for j=1,accessoryCfg.unLockPart do
            local aVo=accessoryVoApi:getAccessoryByPart(i,j)
            if(aVo~=nil)then
                total=total+aVo.rank
            end
        end
    end
    return total
end

function powerGuideVoApi:checkCanSmelt()
    local result=false
    for i=1,4 do
        for j=1,accessoryCfg.unLockPart do
            local canUpgrade=accessoryVoApi:checkCanSmelt(i,j)
            if(canUpgrade==0)then
                return canUpgrade
            elseif(canUpgrade>=20 and canUpgrade<30)then
                result=canUpgrade
            end
        end
    end
    return result
end

function powerGuideVoApi:getEquipedAccessoryScore()
    local total=0
    local num = 0--未达到最大品质的配件位
    if base.ifAccessoryOpen~=1 then
        return total,num
    end
    local unLockPart=accessoryVoApi:getUnlockPartByLv(playerVoApi:getPlayerLevel())
    local maxQuality = accessoryVoApi:getMaxQuality()
    for i=1,4 do
        for j=1,unLockPart do
            local aVo=accessoryVoApi:getAccessoryByPart(i,j)
            if(aVo~=nil)then
                local quality=tonumber(aVo:getConfigData("quality"))
                total=total+quality
                if quality < maxQuality then
                    num = num + 1  
                end
            else
                num = num + 1
            end
        end
    end
    return total,num
end

--旧版配件品质之更好的配件
-- function powerGuideVoApi:getUnEquipedPurpleAccessoryNum()
--     local total=0
--     if base.ifAccessoryOpen~=1 then
--         return total
--     end
--     local allAccessory=accessoryVoApi:getAccessoryBag()
--     if allAccessory ~= nil then
--         for k,v in pairs(allAccessory) do
--             local quality=tonumber(v:getConfigData("quality"))
--             if(quality>2)then
--                 local tankID=v:getConfigData("tankID")
--                 local part=v:getConfigData("part")
--                 local equipedAvo=accessoryVoApi:getAccessoryByPart(tankID,part)
--                 if(equipedAvo==nil or tonumber(equipedAvo:getConfigData("quality"))<quality)then
--                     total=total+1
--                 end
--             end
--         end
--     end
--     return total
-- end

function powerGuideVoApi:getWorstPower()
    local bestTanks=self:getBestTankTb()
    local minPower
    for k,v in pairs(bestTanks) do
        local power=math.pow(1,0.7)*v[3]
        if(minPower==nil or minPower>power)then
            minPower=power
        end
    end
    if(minPower==nil)then
        minPower=0
    end
    return minPower
end

function powerGuideVoApi:getTankNumInBestTanks()
    local bestTanks=self:getBestTankTb()
    local count=0
    for k,v in pairs(bestTanks) do
        count=count+v[2]
    end
    return count
end

--获得异星武器百分比
function powerGuideVoApi:getAlienWeaponPercent(idx)
    if alienWeaponVoApi and alienWeaponVoApi.weaponWear then
        local maxLv = alienWeaponVoApi:weaponUpgradeMaxLv("aw1")
        local percent = 0
        local sum = 0
        local maxSlv = 0
        local num = 6--未满足条件的数量
        local cfg
        local wVo
        local showId
        if alienWeaponVoApi.weaponBag and SizeOfTable(alienWeaponVoApi.weaponBag) < num then
            num = SizeOfTable(alienWeaponVoApi.weaponBag)
        end
        for k,v in pairs(alienWeaponVoApi.weaponWear) do
            if v then
                if idx == 1 then
                    cfg = alienWeaponVoApi:getWeaponCfgById(v)
                    if cfg and cfg.color then
                        sum  = sum + (cfg.color - 1)
                        if cfg.color >= 5 then
                            num = num - 1
                        else
                            if showId == nil then
                                showId = v
                            end
                        end
                    end
                elseif idx == 2 then
                    wVo = alienWeaponVoApi:getWeaponVoById(v)
                    if wVo and wVo.lv then
                        sum = sum + wVo.lv
                        if wVo.lv >= maxLv then
                            num = num - 1
                        else
                            if showId == nil then
                                showId = v
                            end
                        end
                    end
                elseif idx == 3 then
                    wVo = alienWeaponVoApi:getWeaponVoById(v)
                    if wVo and wVo.sLv then
                        sum = sum + wVo.sLv
                        local theMax = alienWeaponVoApi:weaponAdvanceMaxLv(wVo.id,true)
                        maxSlv = maxSlv + theMax
                        if wVo.sLv >= maxSlv then
                            num = num - 1
                        else
                            if showId == nil then
                                showId = v
                            end
                        end
                    end
                end
            end
        end

        if sum > 0 then
            if idx == 1 then
                percent = sum/(6 * 4) -- 6个位置，4 每个位置上都是橙色的
            elseif idx == 2 then
                percent = sum/(6 * maxLv)
            elseif idx == 3 and maxSlv > 0 then
                percent = sum/maxSlv
            end
        end
        if percent > 1 then
            percent = 1
        end
        return percent,num,showId
    end
    return 0,6,nil
end


--获得超级装备百分比
function powerGuideVoApi:getBattleEquipPercent(idx)
    --最大出征队列数
    local fleetsNums=Split(playerCfg.actionFleets,",")[playerVoApi:getVipLevel()+1] 
    if superEquipVoApi and fleetsNums then
        local num = tonumber(fleetsNums)--未满足条件的数量
        local maxLv1 = playerVoApi:getMaxLvByKey("unlockSequipColor4")
        local maxLv2 = playerVoApi:getMaxLvByKey("unlockSequipColor5")
        local totalMaxLv = num * maxLv2

        local allEquip = superEquipVoApi:getEquipList()
        local selectNum = 0
        local cloneEquip = {}
        local maxColor = 5
        if redEquipVoApi:isOpen()==true then
            maxColor = 6
        end
        if allEquip then
            for i=maxColor,1,-1 do
                local tmp = allEquip[i]
                if selectNum >= num then
                    break
                else
                    if tmp and SizeOfTable(tmp)>0 then
                        for k,v in pairs(tmp) do
                            if v then
                                local cfg = superEquipVoApi:getEquipCfgById(v.id)
                                if cfg.etype == 1 then
                                    for j=1,v.num do
                                        table.insert(cloneEquip,{v.id,cfg.qiangdu})
                                        selectNum = selectNum + 1
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end

        local function sortFunc(a,b)
            return a[2]>b[2]
        end
        table.sort(cloneEquip,sortFunc)

        local percent = 0
        local sum = 0
        
        local maxRiseStar = 0

        local cfg,v
        for i=1,num do
            v = cloneEquip[i]
            if v  then
                cfg = superEquipVoApi:getEquipCfgById(v[1])
                if idx == 1 then
                    if cfg and cfg.color then--绿色1 蓝色2 紫色3 橙色4
                        sum  = sum + cfg.color
                        if cfg.color >= maxColor then
                            num = num - 1
                        end
                    end
                elseif idx == 2 then
                    if cfg and cfg.lv then

                        local addLv = cfg.lv
                        if addLv < 1 then
                            addLv = 1
                        end
                        sum = sum + addLv

                        local maxLv = maxLv2
                        if cfg.color == 4 then
                            maxLv = maxLv1
                        elseif cfg.color ~= 5 and cfg.color ~= 6 then
                            maxLv = addLv
                        end

                        --如果当前超级装备的等级已经达到最大等级了，那么就完成了一个
                        if addLv >= maxLv then
                            num = num - 1
                        end
                        totalMaxLv = totalMaxLv - maxLv2
                        totalMaxLv = totalMaxLv + maxLv
                    end
                elseif idx==3 then
                    local equipVo = redEquipVoApi:getEquipDataById(v[1])
                    local riseStar = equipVo~=nil and equipVo.riseStar or 0
                    local starNum = cfg.starNum or 5
                    local stepNum = cfg.stepNum or 5
                    maxRiseStar = maxRiseStar + starNum*stepNum
                    sum = sum + riseStar
                    if riseStar>=(starNum*stepNum) then
                        num = num - 1
                    end
                end
            end
        end
        
        if sum > 0 then
            if idx == 1 then
                percent = sum/(tonumber(fleetsNums) * maxColor) --maxColor 最大品质
            elseif idx == 2 and totalMaxLv > 0 then
                percent = sum/totalMaxLv
            elseif idx == 3 and maxRiseStar > 0 then
                percent = sum/maxRiseStar
            end
        end
        if percent > 1 then
            percent = 1
        end
        return percent,num
    end
    return 0,fleetsNums
end

function powerGuideVoApi:getBestHeroTb()
    if self.bestHeroTb == nil then
        self.bestHeroTb = {}
        if base.heroSwitch == 1 then
            local heroList = heroVoApi:getHeroList()
            local attrTb = {}
            for k,v in pairs(heroList) do
                if v and v.hid then
                    local fightingAttr = heroVoApi:getFightingByHeros(v.hid)
                    table.insert(attrTb,{id = v.hid,value = fightingAttr})
                end
            end
            local function sortFunc(a,b)
                return a.value>b.value
            end
            table.sort(attrTb,sortFunc)
            for i=1,6 do
                if attrTb[i] then
                    self.bestHeroTb[i] = attrTb[i].id
                end
            end
        end
    end
    return self.bestHeroTb
end

function powerGuideVoApi:getBestTankTb()
    if self.bestTankTb == nil then
        -- self.bestTankTb = tankVoApi:getBestTanks()

        -- 最大战力
        local bestTab={}
        local temTanks=tankVoApi:getAllTanks()
        local singleTankFighting={}
        local num=playerVoApi:getTotalTroops(nil,true)
        for k,v in pairs(temTanks) do
            singleTankFighting[k]=tankVoApi:getSingleTankFighting(k)
            local numTank=v[1]
            if numTank>num then
                local count=math.floor(numTank/num)
                if count>6 then
                    count=6
                end
                for i=1,count,1 do
                    table.insert(bestTab, {k,num,singleTankFighting[k]})
                end
                local otherCount=numTank%num
                if otherCount>0 then
                    table.insert(bestTab, {k,otherCount,singleTankFighting[k]})
                end                
            else
                if numTank>0 then
                    table.insert(bestTab, {k,numTank,singleTankFighting[k]})
                end
            end
        end

        local sortTb=function(a,b)
            return math.pow(a[2],0.7)*a[3] > math.pow(b[2],0.7)*b[3]
        end
        table.sort(bestTab,sortTb)

        
        self.bestTankTb={}
        for k,v in pairs(bestTab) do
            if k<=6 and v[2]>0 then
                table.insert(self.bestTankTb,k,v)
            end
        end
    end
    return self.bestTankTb
end

--得到当前品质最高的将领
function powerGuideVoApi:getMaxQualityHero()
    if base.heroSwitch == 1 then
        local heroList = heroVoApi:getHeroList()
        local quality = 0 
        local heroId
        local maxQuality = heroVoApi:getHeroMaxQuality()
        for k,v in pairs(heroList) do
            if v and v.productOrder and v.hid and v.productOrder > quality then
                quality = v.productOrder
                heroId = v.hid
                if quality == maxQuality then
                   return heroId
                end 
            end
        end
        return heroId
    end
    return nil
end

--将领品质
function powerGuideVoApi:getHeroQuaLityPercent(idx)
    if idx == 4 then
        return self:getHeroEquipPercent()
    elseif idx == 5 then
        return self:getHeroAdjutantPercent()
    end
    local percent = 0
    local num = 0
    if base.heroSwitch == 1 then
        local maxValue
        local attrTb = self:getBestHeroTb()
        if idx == 1 then
            maxValue = heroVoApi:getHeroMaxQuality()
            num = 6--六个位置
        elseif idx == 2 then
            maxValue = heroVoApi:getHeroMaxLevel()

            local pLv = playerVoApi:getPlayerLevel()
            if maxValue > pLv then
                maxValue = pLv
            end

            num = SizeOfTable(attrTb)
        elseif idx == 3 then
            maxValue = 0
            num = SizeOfTable(attrTb)
        end
        local sum = 0
        local heroVo
        for i=1,6 do
            if attrTb[i] then
                heroVo = heroVoApi:getHeroByHid(attrTb[i])
                if heroVo then
                    if idx == 1 then
                        sum = sum + heroVo.productOrder
                        if heroVo.productOrder >= maxValue then
                            num = num - 1
                        end
                    elseif idx == 2 then
                        sum = sum + heroVo.level
                        if heroVo.level >= maxValue then
                            num = num - 1
                        end
                    elseif idx == 3 then
                        --所有将领技能等级之和/将领当前品质开放的技能在当前品质下可升级的最大等级之和
                        for k1,v1 in pairs(heroVo.skill) do
                            if v1 > 0 then
                                sum = sum + v1
                            end
                        end

                        for k2,v2 in pairs(heroVo.honorSkill) do
                            if v2 and v2[2] and v2[2]> 0 then
                                sum = sum + v2[2]
                            end
                        end

                        for sk,sv in pairs(heroListCfg[heroVo.hid].skills) do
                            if heroVo.skill[sv[1]] or  heroVo.honorSkill[sv[1]] then
                                maxValue = maxValue + sv[2][heroVo.productOrder]
                            end
                        end
                    end
                end
            end
        end

        if sum > 0 and maxValue > 0 then
            if idx == 1 or idx == 2 then
                percent =  sum/(maxValue * 6)
            elseif idx == 3 then
                percent = sum/maxValue
            elseif idx == 4 then
                percent = maxValue
            end
        end
        if percent > 1 then
            percent = 1
        end
    end
    return percent,num
end

--将领装备
function powerGuideVoApi:getHeroEquipPercent()
    local percent = 0
    local num = 0--六个位置
    local addTotalValue = 0
    if base.heroSwitch == 1 then
        -- 后端version限制的等级
        local unEquipLevel = playerVoApi:getMaxLvByKey("unEquipLevel")
        local maxQuality = heroVoApi:getHeroMaxQuality()
        local attrTb = self:getBestHeroTb()
        num = SizeOfTable(attrTb) * 6
        local qsum,psum,asum = 0,0,0
        local qTotal,pTotal,aTotal = 0,0,0
        local heroVo
        for i=1,6 do
            if attrTb[i] then
                heroVo = heroVoApi:getHeroByHid(attrTb[i])
                if heroVo then
                    local equipList = heroEquipVoApi:getEquipVo(heroVo.hid)
                    for j=1,6 do
                        local sid = "e"..j
                        local qlevel=1
                        local plevel=1
                        local alevel=0
                        local flag = true--是否完成的标志
                        if equipList and equipList.eList and equipList.eList[sid] then
                            qlevel = equipList.eList[sid][1]
                            plevel = equipList.eList[sid][2]
                            alevel = equipList.eList[sid][3]
                        end
                        qsum = qsum + qlevel
                        psum = psum + plevel
                        asum = asum + alevel

                        local maxLevel = heroEquipVoApi:getCanUpgradeMaxUpLevel(plevel)
                        qTotal = qTotal + maxLevel
                        if qlevel < maxLevel then
                            flag = false
                        end

                        --将领的品质决定装备的最大进阶等级
                        local curMaxLv = equipCfg.upgradeLimit[maxQuality]--heroVo.productOrder
                        if curMaxLv < unEquipLevel then
                            curMaxLv = unEquipLevel
                        end

                        pTotal = pTotal + curMaxLv

                        if plevel < curMaxLv then
                            flag = false
                        end

                        local awakenMaxLv = heroEquipVoApi:getAwakenMaxLevel(heroVo.hid,sid)
                        aTotal = aTotal + awakenMaxLv

                        if alevel < awakenMaxLv then
                            flag = false
                        end
                        if flag == true then
                            num = num - 1
                        end
                    end
                end
            end
        end
        if qsum > 0 and qTotal > 0  then
            local qPer = qsum/qTotal
            if qPer > 1 then
                qPer = 1
            end
            percent = qPer * 0.35
            addTotalValue = addTotalValue + qPer * 0.16
        end
        if psum > 0 and pTotal > 0 then
            local pPer = psum/pTotal
            if pPer > 1 then
                pPer = 1
            end
            percent = percent + pPer * 0.35
            addTotalValue = addTotalValue + pPer * 0.14
        end
        if asum > 0 and aTotal > 0 then
            local aPer = asum/aTotal
            if aPer > 1 then
                aPer = 1
            end
            percent = percent + aPer * 0.3
            addTotalValue = addTotalValue + aPer * 0.1
        end
        if percent > 1 then
            percent = 1
        end
    end
    return percent,num,addTotalValue
end

--将领副官
function powerGuideVoApi:getHeroAdjutantPercent()
    local percent = 0
    local num = 0 -- 最多装备副官数量
    if base.heroSwitch == 1 then
        local nowPower = 0 -- 当前副官强度
        -- 最大副官强度，副官最高品质
        local maxPower,maxQuality = heroAdjutantVoApi:getAdjPowerMax()
        local adjCfg = heroAdjutantVoApi:getAdjutantCfg()
        local attrTb = self:getBestHeroTb()
        local heroEquipAdjNum = #adjCfg.needHeroStar
        num = SizeOfTable(attrTb) * heroEquipAdjNum
        local adjMaxNum = 0
        for i=1,6 do
            local heroVo = heroVoApi:getHeroByHid(attrTb[i])
            if heroVo then
                local adjList = heroAdjutantVoApi:getAdjutant(heroVo.hid)
                if adjList then
                    -- 统计副官强度
                    for k,v in pairs(adjList) do
                        local cfg = adjCfg.adjutantList[v[3]]
                        if cfg then
                            nowPower = nowPower + (cfg.lvPower[v[4]] or 0)
                            if cfg.quality>=maxQuality and v[4]>=cfg.lvMax then
                                adjMaxNum = adjMaxNum + 1
                            end
                        end
                    end
                end
                -- 统计成就强度
                local adjLvNum = heroAdjutantVoApi:getAdjutantTotalLevel(heroVo.hid)
                for k,v in pairs(adjCfg.chainEffectList) do
                    if adjLvNum>=v.totalLv then
                        nowPower = nowPower + (v.power or 0)
                    end
                end
            end
        end
        -- 统计连锁反应
        for k,v in pairs(adjCfg.achieveEffectList) do
            if heroAdjutantVoApi:checkLinkActive(v.index)==true then
                nowPower = nowPower + (v.power or 0)
            end
        end
        percent = nowPower/maxPower
        num = num - adjMaxNum
    end
    return percent,num
end

function powerGuideVoApi:getArmorMatrixPercent(idx)
    if armorMatrixVoApi then
        local armorInfo = armorMatrixVoApi:getArmorMatrixInfo()
        if armorInfo and armorInfo.used then
            local usedArmor = armorInfo.used

            local playerLevel=playerVoApi:getPlayerLevel()
            local levelLimit=armorCfg.upgradeMaxLv[SizeOfTable(armorCfg.upgradeMaxLv)]
            if levelLimit>playerLevel then
                levelLimit=playerLevel
            end

            local percent = 0
            local sum = 0
            local num = 36--未满足条件的数量
            local cfg
            local wVo
            for k,v in pairs(usedArmor) do
                if v and SizeOfTable(v) > 0 then
                    for k1,v1 in pairs(v) do
                        if v1 then
                            local mid,level=armorMatrixVoApi:getMidAndLevelById(v1)
                            if idx == 1 then
                                cfg = armorMatrixVoApi:getCfgByMid(mid)
                                if cfg and cfg.quality then
                                    local addSun = 0
                                    if armorMatrixVoApi:checkArmorShopOpen()==true then
                                        if cfg.quality == 1 then
                                            addSun = 1
                                        elseif cfg.quality == 2 then
                                            addSun = 3
                                        elseif cfg.quality == 3 then
                                            addSun = 5
                                        elseif cfg.quality == 4 then
                                            addSun = 10
                                        elseif cfg.quality == 5 then
                                            addSun = 15
                                        end
                                        sum  = sum + addSun
                                        if addSun >= 15 then
                                            num = num -1
                                        end
                                    else
                                        if cfg.quality == 1 then
                                            addSun = 1
                                        elseif cfg.quality == 2 then
                                            addSun = 3
                                        elseif cfg.quality == 3 then
                                            addSun = 5
                                        elseif cfg.quality == 4 then
                                            addSun = 10
                                        end
                                        sum  = sum + addSun
                                        if addSun >= 10 then
                                            num = num -1
                                        end
                                    end
                                end
                            elseif idx == 2 then
                                if level and level > 0 then--绿色1 蓝色2 紫色3 橙色4
                                    sum = sum + level
                                    if level >= levelLimit then
                                        num = num - 1
                                    end
                                end
                            end
                        end
                    end
                end
            end
            
            if sum > 0 then
                if idx == 1 then
                    if armorMatrixVoApi:checkArmorShopOpen()==true then
                        percent = sum/(15 * 6 * 6) --15 是橙色品质对应的占比
                    else
                        percent = sum/(10 * 6 * 6) --10 是紫色品质对应的占比
                    end
                elseif idx == 2 then
                    percent = sum/(levelLimit * 6 * 6)
                end
            end
            return percent,num
        end
    end
    return 0,36
end

--徽章品质
function powerGuideVoApi:getMedalQuaLityPercent(idx)
    local percent = 0
    local num = 0
    if base.medalSwitch == 1 then
        local maxValue
        local maxNum = medalVoApi:getEquipNum()
        num = maxNum
        if idx == 1 then
            maxValue = medalVoApi:getMaxquality()
        elseif idx == 2 then
            maxValue = 0
        elseif idx == 3 then
            maxValue = 0
        end
        local sum = 0
        local medalId
        local medalVo
        for i=1,maxNum do
            medalId = medalVoApi:getMedalIDByPos(i)
            if medalId and medalId ~= 0 then
                medalVo = medalVoApi:getMedalVoById(medalId)
                if medalVo then
                    local quality = medalVo:getCfgQuality()
                    if idx == 1 then
                        local tValue = medalVoApi:getQualityScore(quality)
                        sum = sum + tValue
                        if tValue >= maxValue then
                            num = num - 1
                        end
                    elseif idx == 2 then
                        local maxLv = medalVoApi:getQualityMaxLv(quality)
                        local pLv = playerVoApi:getPlayerLevel()
                        if maxLv > pLv then
                            maxLv = pLv
                        end
                        local level = medalVo:getLevel()
                        maxValue = maxValue + maxLv
                        sum = sum + level
                        if level >= maxLv then
                            num = num - 1
                        end
                    elseif idx == 3 then
                        local maxRank = medalVoApi:getQualityMaxRank(quality)
                        local pLv = math.floor(playerVoApi:getPlayerLevel()/10)
                        if maxRank > pLv then
                            maxRank = pLv
                        end
                        local rank = medalVo:getRank()
                        maxValue = maxValue + maxRank
                        sum = sum + rank
                        if rank >= maxRank then
                            num = num - 1
                        end
                    end
                end
            end
        end

        if sum > 0 and maxValue > 0 then
            if idx == 1 then
                percent =  sum/(maxValue * maxNum)
            else
                percent = sum/maxValue
            end
        end

        if percent > 1 then
            percent = 1
        end
    end
    return percent,num
end

--战术组件
function powerGuideVoApi:getTacticalQuaLityPercent(idx)
    local percent = 0
    local num = 0
    if tacticalVoApi:isOpen() == 1 then
        local maxValue
        local maxNum = 6
        if idx == 1 then
            maxValue = tacticalVoApi:getMaxLevel()
            num = maxNum
        elseif idx == 2 then
            maxValue = tacticalVoApi:getMaxStar()
            num = maxNum
        elseif idx == 3 then
            maxValue = tacticalVoApi:getMaxQuality()
            num = maxNum * 3
        elseif idx == 4 then
            maxValue = SizeOfTable(componentUpCfg.lvup)
            num = zjtzVoApi:getTotalLv()
        elseif idx == 5 then
            maxValue = SizeOfTable(componentUpCfg.rankup)
            num = zjtzVoApi:getTotalZjtzIdx()
        elseif idx == 6 then
            maxValue = 12
            num = zjtzVoApi:getTotalQNum()
        end
        local sum = 0
        for i=1,maxNum do
            local curLv,curStar,curRank = tacticalVoApi:getCurBaseByPos(i)
            if idx == 1 then
                sum = sum + curLv
                if curLv >= maxValue then
                    num = num - 1
                end
            elseif idx == 2 then
                sum = sum + curStar * 6 + curRank
                if curStar >= maxValue then
                    num = num - 1
                end
            elseif idx == 3 then
                for j=1,3 do
                    local chipId,chipStatus = tacticalVoApi:getChipByPosAndIndex(i,j)
                    local chipCfg = tacticalVoApi:getChipCfgById(chipId)
                    if chipCfg and chipCfg.color then
                        sum = sum + chipCfg.color
                        if chipCfg.color >= maxValue then
                            num = num - 1
                        end
                    end
                end
            elseif idx == 4 or idx == 5 or idx == 6 then
                sum = num
            end
        end

        if sum > 0 and maxValue > 0 then
            if idx == 1 then
                percent = sum/(maxValue * 6)
            elseif idx == 2 then
                percent = sum/(maxValue * 6 * maxNum)  --这里的6不是位置数，是公式maxstar * 6 + maxrank
            elseif idx == 3 then
                percent = sum/(maxValue * maxNum * 3)    
            elseif idx == 4 or idx == 5 or idx == 6 then
                percent = sum/(maxValue * 6)
            end
        end

        if percent > 1 then
            percent = 1
        end
    end
    return percent,num
end

-- testai
function powerGuideVoApi:getAIPercent(idx)
    -- 找分母
    local allAIVoTb={}
    local allAiTb=aiTroopsCfg.aiList
    for k,v in pairs(allAiTb) do
        if v.quality==5 and v.isShow==1 then
            local aiVo=aiVo:new(v.aid, {50,25})
            table.insert(allAIVoTb, aiVo)
        end
    end

    -- 按强度排序，找出最大的3个就是分母
    local function sortFun(a,b)
        return a:getQD()>b:getQD()
    end
    table.sort(allAIVoTb, sortFun)

    local function getQdTb(aiVo)
        if aiVo then
            local qd1=aiVo.levelList.qiangdu[aiVo.lv] or 0
            local qd2=aiVo.strenList.qiangdu[aiVo.qhLv] or 0
            local qd3=aiVo.aiCfg.qiangdu
            return qd1,qd2,qd3
        else
            return 0,0,0
        end
    end

    local maxLvQd,maxQhQd,maxPzQd=0,0,0
    for i=1,3 do
        local q1,q2,q3=getQdTb(allAIVoTb[i])
        maxLvQd=maxLvQd+q1
        maxQhQd=maxQhQd+q2
        maxPzQd=maxPzQd+q3
    end

    -- 找分子
    local fzAiVoTb=AITroopsFleetVoApi:getTroops1()

    local maxLvQd2,maxQhQd2,maxPzQd2=0,0,0
    for i=1,3 do
        local q1,q2,q3=getQdTb(fzAiVoTb[i])
        maxLvQd2=maxLvQd2+q1
        maxQhQd2=maxQhQd2+q2
        maxPzQd2=maxPzQd2+q3
    end

    -- print("maxLvQd2,maxLvQd.....", maxLvQd2,maxLvQd)
    -- print("maxQhQd2,maxQhQd.....", maxQhQd2,maxQhQd)
    -- print("maxPzQd2,maxPzQd.....", maxPzQd2,maxPzQd)

    if idx==1 then
        return maxLvQd2/maxLvQd, 3
    elseif idx==2 then
        return maxQhQd2/maxQhQd, 3
    elseif idx==3 then
        return maxPzQd2/maxPzQd, 3
    end

    return 0,3
end

function powerGuideVoApi:getClassContentData(classIndex,addContent)
    if addContent == nil then
        addContent = true
    end
    if self.classDataTb == nil or  self.classDataTb[classIndex] == nil then
        if self.classDataTb == nil then
            self.classDataTb = {}
        end
        local classData={}--{大类名称，{百分比,是否可以点击,下面的文字,图片,上面的文字}，大类百分比}
        local totalPercent--每一项在种类中所占的比重
        local totalValue = 0
        local picStr
        local upStr
        local downStr
        local percent=0
        local clickable=false
        if classIndex == self.CLASS_player then--角色
            --大类名字/图片/小类信息/总百分比
            classData = {getlocal("player_playerName"),{},0}
            if addContent == true then
                totalPercent = {0.1,0.1,0.28,0.1,0.2,0.2,0.02}
                for idx=1,7 do
                    percent = 0
                    picStr = nil
                    upStr = nil
                    downStr = nil
                    clickable=false
                    if(idx==1)then--统率等级
                        percent=playerVoApi:getTroops()/playerVoApi:getPlayerLevel()
                        if(playerVoApi:getTroops()>=playerVoApi:getPlayerLevel())then
                            clickable=false
                        else
                            clickable=true
                        end
                    elseif(idx==2)then--技能等级
                        local allSkills=skillVoApi:getAllSkills()
                        local totalSkill=0
                        for k,v in pairs(allSkills) do
                            totalSkill=totalSkill+v.level
                        end
                        -- local skillLimit=#playerSkillCfg*playerVoApi:getPlayerLevel()
                        local skillLimit
                        if(base.nbSkillOpen==1 and playerVoApi:getPlayerLevel()>=playerSkillCfg.openlevel)then
                            --陶也给的特殊算法，参数是什么意思得问陶也
                            skillLimit=playerVoApi:getPlayerLevel()*( 4 + 8 + 2 + 8 ) + 12*5 - 500
                        else
                            --以前只有12个技能
                            skillLimit=12*playerVoApi:getPlayerLevel()
                        end
                        percent=totalSkill/skillLimit
                        
                        if(totalSkill>=skillLimit)then
                            clickable=false
                        else
                            clickable=true
                        end
                    elseif(idx==3)then--科技等级
                        local totalTech=0
                        clickable=false
                        local lv,cur,next = playerVoApi:getHonorInfo()
                        local singleLimit=math.min(playerVoApi:getMaxLvByKey("techMaxLevel"),lv)
                        local techLimit=singleLimit*8
                        local buildVo=buildingVoApi:getBuildiingVoByBId(3)
                        if(buildVo and buildVo.level>0)then
                            for i=1,8 do
                                local techVo=technologyVoApi:getTechVoByTId(i)
                                if(techVo~=nil)then
                                    totalTech=totalTech+techVo.level
                                end
                                if(techVo.level<singleLimit)then
                                    clickable=true
                                end
                            end
                        end
                        if(techLimit>0)then
                            percent=totalTech/techLimit
                        end
                        if(clickable)then
                            downStr=getlocal("powerGuide_techCanUpgrade")
                        else
                            downStr=getlocal("powerGuide_techCantUpgrade")
                        end
                    elseif(idx==4)then--军团科技等级
                        
                        local selfAlliance=allianceVoApi:getSelfAlliance()
                        if(selfAlliance==nil)then
                            clickable=false
                            downStr=getlocal("noAlliance")
                        else
                            local totalLv=0
                            local lvLimit=0
                            for i=11,14 do
                                local skillCfg=allianceSkillCfg[i]
                                local skillID=tonumber(skillCfg.sid)
                                totalLv=totalLv+allianceSkillVoApi:getSkillLevel(skillID)
                                lvLimit=lvLimit+(selfAlliance.level or 0)
                            end
                            if(lvLimit>0)then
                                percent=totalLv/lvLimit
                            end
                            local donateCount=0
                            for i=1,5 do
                                local count=allianceVoApi:getDonateCount(i)
                                donateCount=donateCount+count
                            end
                            local donateMaxCount=allianceVoApi:getDonateMaxNum()*5
                            downStr=getlocal("powerGuide_allianceDonate",{donateCount,donateMaxCount})
                            if(donateCount>=donateMaxCount)then
                                clickable=false
                            elseif(totalLv<lvLimit)then
                                clickable=true
                            end
                        end
                        if(base.isAllianceOpen~=true)then
                            downStr=""
                            clickable=false
                        end
                    elseif(idx==5)then--兵种强度
                        local tankID,bestPower=tankVoApi:getBestTankCanProduce()
                        if(tankID)then
                            picStr = tankCfg[tankID].icon
                            local worstPower=self:getWorstPower()
                            if(bestPower>0)then
                                percent=worstPower/bestPower
                            end
                            downStr=getlocal("powerGuide_produceTankPowerDesc",{getlocal(tankCfg[tankID].name)})
                            if(worstPower<bestPower)then
                                clickable=true
                            else
                                clickable=false
                            end
                        else
                            picStr = "Icon_tan_ke_gong_chang.png"
                            downStr=getlocal("powerGuide_produceTankNoTank")
                            clickable=false
                        end
                    elseif(idx==6)then--出战部队满编
                        
                        local totalNum=self:getTankNumInBestTanks()
                        local limitNum=(playerVoApi:getTroopsLvNum()+playerVoApi:getExtraTroopsNum(nil,true))*6
                        if(limitNum>0)then
                            percent=totalNum/limitNum
                        end
                        if(percent<1)then
                            downStr=getlocal("powerGuide_tankNumDesc",{limitNum-totalNum})
                        else
                            downStr=getlocal("powerGuide_tankNumDesc2")
                        end
                        local buildVo=buildingVoApi:getBuildiingVoByBId(11)
                        if(buildVo and buildVo.level and buildVo.level>0)then
                            if(percent<1)then
                                clickable=true
                            else
                                clickable=false
                            end
                        else
                            clickable=false
                        end
                    elseif(idx==7)then--个人繁荣度
                        if base.switchBoom==1 then
                            percent = boomVoApi:getBoomPercent()
                        end
                        
                        if percent<1 then
                            downStr=getlocal("powerGuide_down1_7_0")
                            clickable = true
                        else
                            downStr=getlocal("powerGuide_down1_7_1")
                        end
                    end
                    if percent > 1 then
                        percent = 1
                    end
                    totalValue = totalValue + percent * totalPercent[idx]
                    classData[2][idx]={percent,clickable,downStr,picStr,upStr}
                end
            end
        elseif classIndex == self.CLASS_armor then--海兵方阵
            classData = {getlocal("armorMatrix"),{},0}
            if addContent == true then
                totalPercent = {0.5,0.5}
                local roleMaxLv = playerVoApi:getMaxLvByKey("roleMaxLevel")
                for idx=1,2 do
                    local per,num = self:getArmorMatrixPercent(idx)
                    percent = per
                    if percent < 1 then
                        clickable = true
                        downStr = getlocal("powerGuide_down2_2_0",{num})
                    else
                        clickable = false
                        downStr = getlocal("powerGuide_down2_1_1")
                    end

                    totalValue = totalValue + percent * totalPercent[idx]
                    if percent > 1 then
                        percent = 1
                    end
                    classData[2][idx]={percent,clickable,downStr}
                end
            end
        elseif classIndex == self.CLASS_accessory then--配件
            classData = {getlocal("accessory"),{},0}
            if addContent == true then
                totalPercent = {0.25,0.28,0.29,0.18}
                local maxNum = 3
                if accessoryVoApi:succinctIsOpen() == true then
                    maxNum = 4
                end
                for idx=1,4 do
                    percent = 0
                    clickable=false
                    if(idx==1)then--已装配件品质
                        local ownedNum,num=self:getEquipedAccessoryScore()
                        local maxQuality = accessoryVoApi:getMaxQuality()
                        local limitNum=accessoryVoApi:getUnlockPartByLv(playerVoApi:getPlayerLevel())*maxQuality*4
                        if(limitNum>0)then
                            percent=ownedNum/limitNum
                        end
                        
                        if(ownedNum<limitNum)then
                            clickable=true
                        else
                            clickable=false
                        end
                        if(base.ifAccessoryOpen~=1)then
                            clickable=false
                        end
                        classData[2][idx]={percent,clickable,{num}}
                    elseif(idx==2)then--配件强化等级
                        local totalLv=self:getAccessoryTotalLv()
                        local lvLimit=accessoryVoApi:getUnlockPartByLv(math.min(playerVoApi:getPlayerLevel(),playerVoApi:getMaxLvByKey("roleMaxLevel")))*playerVoApi:getPlayerLevel()*4
                        if(lvLimit>0)then
                            percent=totalLv/lvLimit
                        end
                        classData[2][idx]={percent}
                    elseif(idx==3)then--配件改造等级
                        local totalRank=self:getAccessoryTotalRank()
                        local maxQuality=accessoryVoApi:getMaxQuality()
                        local smeltMaxRank=accessoryVoApi:getSmeltMaxRank(maxQuality)
                        local rankLimit=accessoryVoApi:getUnlockPartByLv(playerVoApi:getPlayerLevel())*smeltMaxRank*4
                        if(rankLimit>0)then
                            percent=totalRank/rankLimit
                        end
                        classData[2][idx]={percent}
                    elseif(idx==4)then--配件精炼强度
                        local per,num = self:getAccessoryTotalSuccinct()
                        percent = per
                        classData[2][idx]={percent,nil,{num}}
                    end
                    totalValue = totalValue + percent * totalPercent[idx]
                    
                end
            end
        elseif classIndex == self.CLASS_hero then--将领
            classData = {getlocal("heroTitle"),{},0}
            if addContent == true then
                totalPercent = {0.16,0.2,0.12,0.3,0.2}
                local typeNum = 4
                if base.adjSwitch == 1 then
                    typeNum = 5
                end
                for idx=1,typeNum do--将领品质/将领等级/将领技能等级/将领装备强度/将领副官
                    local per,num,addTotalPer = self:getHeroQuaLityPercent(idx)
                    percent = per
                    if addTotalPer then
                        totalValue = totalValue + addTotalPer
                    else
                        totalValue = totalValue + percent * totalPercent[idx]
                    end
                    classData[2][idx]={percent,nil,{num}}
                end
            end
        elseif classIndex == self.CLASS_alienweapon then--异星武器
            classData = {getlocal("alienWeapon"),{},0}
            if addContent == true then
                totalPercent = {0.5,0.25,0.25}
                for idx=1,3 do
                    local per,num,showId = self:getAlienWeaponPercent(idx)
                    percent = per
                    totalValue = totalValue + percent * totalPercent[idx]
                    classData[2][idx]={percent,nil,{num},showId}
                end
            end
        elseif classIndex == self.CLASS_alientech then--异星科技
            classData = {getlocal("alien_tech_title"),{},0}
            if addContent == true then
                totalPercent = {0.5,0.5}
                local treeCfg=alienTechVoApi:getTreeCfg()
                local maxLen = SizeOfTable(treeCfg)
                local getPoint = 0
                local totalPoint = 0
                local cfg
                for idx=1,2 do
                    getPoint = 0
                    totalPoint = 0
                    percent = 0
                    if(idx==1)then--常规军舰
                        for i=1,4 do
                            cfg = treeCfg[i]
                            if cfg then
                                getPoint = getPoint + alienTechVoApi:getPointByType(i)                            
                                totalPoint = totalPoint + cfg.totalPoint
                            end
                        end                    
                    elseif(idx==2)then--特战军舰
                        if maxLen > 4 then
                            for i=5,maxLen do
                                cfg = treeCfg[i]
                                if cfg then
                                    getPoint = getPoint + alienTechVoApi:getPointByType(i)
                                    totalPoint = totalPoint + cfg.totalPoint
                                end
                            end
                        end
                    end
                    if getPoint > 0 and totalPoint > 0 then
                        percent = getPoint/totalPoint
                    end
                    if percent > 1 then
                        percent = 1
                    end
                    totalValue = totalValue + percent * totalPercent[idx]

                    classData[2][idx]={percent,nil,{getPoint}}
                end
            end
        elseif classIndex == self.CLASS_superequip then--超级装备
            classData = {getlocal("superEquip_title"),{},0}
            if addContent == true then
                local maxIdx = 2
                totalPercent = {0.6,0.4}
                if redEquipVoApi:isOpen()==true then
                    maxIdx = 3
                    totalPercent = {0.4,0.3,0.3}
                end
                for idx=1,maxIdx do
                    local per,num = self:getBattleEquipPercent(idx)--已进行per>1 per = 1 判断
                    percent = per
                    totalValue = totalValue + percent * totalPercent[idx]

                    classData[2][idx]={percent,nil,{num}}
                end
            end
        elseif classIndex == self.CLASS_plane then -- 飞机
            classData = {getlocal("sample_build_name_18"),{},0}
            if addContent == true then
                if planeOverLoadVoApi:checkIsOpen() == 1 then
                    totalPercent = {0.25,0.25,0.25,0.25}
                    for idx=1,4 do
                        local per,num = self:getPlanePercent(idx)--已进行per>1 per = 1 判断
                        percent = per
                        totalValue = totalValue + percent * totalPercent[idx]

                        classData[2][idx]={percent,clickable,{num}}
                    end
                else
                    totalPercent = {0.5,0.5}
                    for idx=1,2 do
                        local per,num = self:getPlanePercent(idx)--已进行per>1 per = 1 判断
                        percent = per
                        totalValue = totalValue + percent * totalPercent[idx]

                        classData[2][idx]={percent,clickable,{num}}
                    end
                end
            end
        elseif classIndex == self.CLASS_tender then -- 补给舰
            classData = {getlocal("sample_build_name_107"),{},0}
            if addContent == true then
                totalPercent = {0.35,0.35,0.3}
                for idx=1,tenderVoApi:getTenderPowerGuideNum() do
                    local per,num = self:getTenderPercent(idx)--已进行per>1 per = 1 判断
                    percent = per
                    totalValue = totalValue + percent * totalPercent[idx]

                    classData[2][idx]={percent,clickable,{num}}
                end
            end
        elseif classIndex == self.CLASS_medal then--徽章
            classData = {getlocal("medal_system"),{},0}
            if addContent == true then
                totalPercent = medalVoApi:getSectionRate()
                for idx=1,3 do--徽章位置的品质/徽章位置的等级/徽章位置的突破
                    local per,num,addTotalPer = self:getMedalQuaLityPercent(idx)
                    percent = per
                    if addTotalPer then
                        totalValue = totalValue + addTotalPer
                    else
                        totalValue = totalValue + percent * totalPercent[idx]
                    end
                    classData[2][idx]={percent,nil,{num}}
                end
            end
        elseif classIndex == self.CLASS_alienArms then -- 异星战略
            classData = {getlocal("alienArms_name"),{},0}
            if addContent == true then
                totalPercent = alienArmsCfg.main.sectionRate
                local totalNum = SizeOfTable(totalPercent)
                for idx=1,totalNum do
                    local per = self:getAlienArmsPercent(idx)
                    percent = per
                    totalValue = totalValue + percent * totalPercent[idx]
                    classData[2][idx]={percent,clickable}
                end
            end
        elseif classIndex == self.CLASS_tactical then--战术组件
            classData = {getlocal("tactical_title"),{},0}
            if addContent == true then
                if tonumber(G_getSwitch("zjtz"))==1 then
                    totalPercent = {0.125,0.175,0.2,0.125,0.225,0.15}
                else
                    totalPercent = {0.25,0.35,0.4}
                end
                
                for idx=1,#totalPercent do--组件等级/组件星级（包括同星效果）/芯片品质
                    local per,num,addTotalPer = self:getTacticalQuaLityPercent(idx)
                    percent = per
                    if addTotalPer then
                        totalValue = totalValue + addTotalPer
                    else
                        totalValue = totalValue + percent * totalPercent[idx]
                    end
                    classData[2][idx]={percent,nil,{num}}
                end
            end
        elseif classIndex == self.CLASS_ai then--AI
            classData = {getlocal("tactical_ai"),{},0}
            if addContent == true then
                totalPercent = {0.285,0.43,0.285}
                for idx=1,3 do
                    local percent,num = self:getAIPercent(idx)
                    totalValue = totalValue + percent * totalPercent[idx]
                    classData[2][idx]={percent,nil,{num}}
                end
            end
        elseif classIndex == self.CLASS_eliteShip then-- 精英战舰
            classData = {getlocal("eliteShip_function1"),{},0}
            if addContent == true then
                totalPercent = {0.15,0.85}
                for idx=1,2 do -- 1：建筑等级 2：战舰星级
                    local per,num,addTotalPer = self:getEliteShipPercent(idx)
                    percent = per
                    if addTotalPer then
                        totalValue = totalValue + addTotalPer
                    else
                        totalValue = totalValue + percent * totalPercent[idx]
                    end
                    classData[2][idx]={percent,nil,{num}}
                end
            end
        elseif classIndex == self.CLASS_armyUniform then -- 军装
            classData = {getlocal("armyUniform_title"),{},0}
            if addContent == true then
                totalPercent = {0.08,0.29,0.26,0.14,0.23}
                for idx=1,5 do
                    local per,num,addTotalPer = self:getArmyUniformPercent(idx)
                    percent = per
                    if addTotalPer then
                        totalValue = totalValue + addTotalPer
                    else
                        totalValue = totalValue + percent * totalPercent[idx]
                    end
                    classData[2][idx]={percent,nil,{num}}
                end
            end
        elseif classIndex == self.CLASS_coordination then -- 协同指挥
            classData = {getlocal("warStatue_title"),{},0}
            if addContent == true then
                totalPercent = {0.15,0.35,0.5}
                for idx=1,3 do
                    local per,num,addTotalPer = self:getCoordinationmPercent(idx)
                    percent = per
                    if addTotalPer then
                        totalValue = totalValue + addTotalPer
                    else
                        totalValue = totalValue + percent * totalPercent[idx]
                    end
                    classData[2][idx]={percent,nil,{num}}
                end
            end
        elseif classIndex == self.CLASS_mecha then
            classData, totalValue = self:getMechaClassData(true)
        elseif classIndex == self.CLASS_strategy then
            classData, totalValue = self:getStrategyCenterClassData(true)
        elseif classIndex == self.CLASS_dockRefit then
            classData, totalValue = self:getDockRefitClassData(true)
        elseif classIndex == self.CLASS_shipformation then
            classData, totalValue = self:getShipFormationClassData(true)
        elseif classIndex == self.CLASS_shipArc then
            classData, totalValue = self:getShipArcClassData(true)
        elseif classIndex == self.CLASS_spy then
            classData, totalValue = self:getSpyClassData(true)
        end
        if addContent == true then
            if totalValue > 1 then
                totalValue = 1
            end
            if totalValue > 0 and classData[3] then
                classData[3] = totalValue
            end
            self.classDataTb[classIndex] = classData
        else--没有内容时就不记录，下次显示详细信息的时候再计算
            return classData
        end
    end
    return self.classDataTb[classIndex]
end

function powerGuideVoApi:showDetailPanel(classIndex,gotoFun,layerNum)
    require "luascript/script/game/scene/gamedialog/playerDialog/powerGuideSmallDialog"
    local classData = powerGuideVoApi:getClassContentData(classIndex)
    local contentDialog = powerGuideSmallDialog:new()
    contentDialog:init(layerNum,classIndex,classData[2],classData[1],gotoFun)
    -- body
end

--获得空战指挥所百分比
function powerGuideVoApi:getPlanePercent(idx)
    local percent,num=0,0
    local slotNum=planeVoApi:getSlotNumByLevel()
    local planeList=planeVoApi:getPlaneList()

    if planeList then
        if idx==1 then -- 技能品质
            -- 5:5个位置能装技能
            local maxupcolor=planeGetCfg.upgrade.maxupcolor
            local totalNum=maxupcolor*5*slotNum
            
            local addNum=0
            for k,v in pairs(planeList) do
                local aSkillTb=v.aSkillTb
                local pSkillTb=v.pSkillTb
                for kk,vv in pairs(aSkillTb) do
                    if vv~=0 then
                        local _,cfg=planeVoApi:getSkillCfgById(vv)
                        local color=cfg.color
                        if color>=maxupcolor then
                            num=num+1
                        end
                        addNum=addNum+color
                    end
                end
                for kk,vv in pairs(pSkillTb) do
                    if vv~=0 then
                        local _,cfg=planeVoApi:getSkillCfgById(vv)
                        local color=cfg.color
                        if color>=maxupcolor then
                            num=num+1
                        end
                        addNum=addNum+color
                    end
                end
            end
            num=5*slotNum-num
            percent=addNum/totalNum
        elseif idx==2 then -- 技能等级
            local maxLv1 = playerVoApi:getMaxLvByKey("pskillUpgrade4Lv")
            local maxLv2 = playerVoApi:getMaxLvByKey("pskillUpgrade5Lv")
            local totalNum=5*slotNum
            local addNum=0

            for k,v in pairs(planeList) do
                local aSkillTb=v.aSkillTb
                local pSkillTb=v.pSkillTb
                for kk,vv in pairs(aSkillTb) do
                    if vv~=0 then
                        local _,cfg=planeVoApi:getSkillCfgById(vv)
                        local lv=cfg.lv
                        if not lv then
                            addNum=addNum+1
                            num=num+1
                        else
                            local color=cfg.color
                            local maxLv=maxLv1
                            if color==5 then
                                maxLv=maxLv2
                            end
                            addNum=addNum+lv/maxLv
                        end
                    end
                end
                for kk,vv in pairs(pSkillTb) do
                    if vv~=0 then
                        local _,cfg=planeVoApi:getSkillCfgById(vv)
                        local lv=cfg.lv
                        if not lv then
                            addNum=addNum+1
                            num=num+1
                        else
                            local color=cfg.color
                            local maxLv=maxLv1
                            if color==5 then
                                maxLv=maxLv2
                            end
                            addNum=addNum+lv/maxLv
                            if lv>=maxLv then
                                num=num+1
                            end
                        end
                    end
                end
            end
            num=5*slotNum-num
            percent=addNum/totalNum
        elseif idx == 3 then--零件
            local totalNum,addNum = 0,0
            local posNum = planeOverLoadVoApi:getPosNums()
            local posCfg
            local partId,partVo
            local guildPara1 = planeOverLoadVoApi:getGuildPara1()
            for i=1,posNum do
                posCfg = planeOverLoadVoApi:getPosCfgByIndex(i)
                if posCfg.open == 1 then
                    totalNum = totalNum + guildPara1[1]
                    partId = planeOverLoadVoApi:getPartIdByPos(i)
                    if partId then
                        partVo = planeOverLoadVoApi:getPartVoById(partId)
                        if partVo then
                            if partVo:getColor() >= 6 then
                                num = num + 1
                            end
                            addNum = addNum + partVo:getLv() * guildPara1[2] + guildPara1[3][partVo:getColor()]
                            if partVo:getRank() > 0 then
                                addNum = addNum + guildPara1[4][partVo:getRank()]
                            end
                        end
                    end
                end
            end
            percent=addNum/totalNum
        elseif idx == 4 then--过载装置
            local totalNum,addNum = 0,0
            -- 当前装备的过载等级之和/（所有开放的控制台能装过载的数量*当前开放的过载强化等级上限）
            local maxRank = planeOverLoadVoApi:getMaxEnhance()
            local posNum = planeOverLoadVoApi:getPosNums()
            local posCfg,holeTb
            local deviceId,deviceVo
            for i=1,posNum do
                posCfg = planeOverLoadVoApi:getPosCfgByIndex(i)
                if posCfg.open == 1 then
                    holeTb = planeOverLoadVoApi:getHoleTbByPos(i)
                    for j=1,SizeOfTable(posCfg.place) do
                        totalNum = totalNum + maxRank
                        if holeTb and holeTb[j] then
                            deviceId = holeTb[j]
                            deviceVo = planeOverLoadVoApi:getDeviceVoById(deviceId)
                            if deviceVo then
                                if deviceVo:getRank() >= maxRank then
                                    num = num + 1
                                    addNum = addNum + maxRank
                                else
                                    addNum = addNum + deviceVo:getRank()
                                end
                            end
                        end
                    end
                end 
            end
            percent=addNum/totalNum
        end
    end

    return percent,num
end

--获得超时空补给舰百分比
function powerGuideVoApi:getTenderPercent(idx)
    local percent,num=0,0
    
    if idx==1 then
        percent = tonumber(tenderVoApi:getLevel()/tenderCfg.main.maxLevel)
    elseif idx==2 then
        percent,num = tonumber(tenderVoApi:getUpgradeLv()/tenderCfg.main.maxIntensify)
    else
        percent = tenderTechVoApi:getTenderTechCanLevelUp()
    end

    return percent,num
end

-- 获得异星战略百分比
function powerGuideVoApi:getAlienArmsPercent(idx)
    local percent = alienArmsVoApi:getArmasTotalLevel(idx)/alienArmsCfg.main.maxLevel[idx]
    return percent
end

--获得精英战舰百分比
function powerGuideVoApi:getEliteShipPercent(idx)
    local percent,num=0,0
    if idx==1 then
        percent = tonumber(eliteShipVoApi:getBuildLv()/eliteShipVoApi:getBuildMaxLv())
        num = eliteShipVoApi:getBuildMaxLv()-eliteShipVoApi:getBuildLv()
    else
        local totalNum = 0
        local maxStarNum = 0
        for k,v in pairs(eliteShipCfg.shipList) do
            if eliteShipVoApi:checkFleetStarMax(k)==true then
                maxStarNum = maxStarNum + 1
            end
            totalNum = totalNum + 1
        end
        percent = tonumber(maxStarNum/totalNum)
        num = totalNum - maxStarNum
    end
    return percent,num
end

--获得军装百分比
function powerGuideVoApi:getArmyUniformPercent(idx)
    return armyUniformVoApi:getArmyUniformClassPercent(idx)
end

-- 获取协同指挥某项战力百分比
function powerGuideVoApi:getCoordinationmPercent(idx)
    return coordinationCommandVoApi:getPowerPercent(idx)
end

-- 获取灭世机甲的所有战力百分比
function powerGuideVoApi:getMechaClassData(addContent)
    local classData = {getlocal("mecha_title"),{},0}
    local totalValue = 0
    if addContent == true then
        local totalPercent = {0.08,0.12,0.38,0.42}
        local num = 4
        if mechaVoApi:checkControlOpen() == true then
            num = 5
            totalPercent = {0.05,0.1,0.3,0.35,0.2}
        end
        for idx=1,num,1 do
            local percent,num = mechaVoApi:getPowerClassPercent(idx)
            totalValue = totalValue + percent * totalPercent[idx]
            classData[2][idx]={percent,nil,{num}}
        end
    end
    return classData, totalValue
end

-- 获取战略中心的所有战力百分比
function powerGuideVoApi:getStrategyCenterClassData(addContent)
    local classData = {getlocal("strategyCenter_text"),{0,0,0,0,0,0},0}
    local totalValue = 0
    if addContent == true then
        local totalPercent = {0.05,0.08,0.2,0.32,0.15,0.2}
        local num = 6
        for idx=1,num,1 do  --getStrategyPercent
            local percent,num = strategyCenterVoApi:getStrategyPercent(idx)
            totalValue = totalValue + percent * totalPercent[idx]
            classData[2][idx]={percent,nil,{num}}
        end
    end
    return classData, totalValue
end

-- 获取舰队编制的所有战力百分比
function powerGuideVoApi:getShipFormationClassData(addContent)
    local classData = {getlocal("sample_build_name_125"),{0,0,0,0},0}
    local totalValue = 0
    if addContent == true then
        local totalPercent = {0.25,0.25,0.25,0.25}
        local num = 4
        for idx=1,num,1 do  --getStrategyPercent
            local percent,num = shipFormationVoApi:getShipFormationPercent(idx)
            totalValue = totalValue + percent * totalPercent[idx]
            classData[2][idx]={percent,nil,{num}}
        end
    end
    return classData, totalValue
end

-- 战舰档案战力百分比
function powerGuideVoApi:getShipArcClassData(addContent)
    local classData = {getlocal("ship_formation_pm_3"),{0,0},0}
    local totalValue = 0
    if addContent == true then
        local totalPercent = {0.4, 0.6}
        for idx=1,2,1 do  --getStrategyPercent
            local percent,num = shipArcVoApi:getShipArcPercent(idx)
            totalValue = totalValue + percent * totalPercent[idx]
            classData[2][idx]={percent,nil,{num}}
        end
    end
    return classData, totalValue
end

-- 获取船坞改造的所有战力百分比
function powerGuideVoApi:getDockRefitClassData(addContent)
    local classData = {getlocal("dockRefit_title"),{},0}
    local totalValue = 0
    if addContent == true then
        local totalPercent = {0.2,0.45,0.35}
        local num = 3
        for idx=1,num,1 do
            local percent,num = dockRefitVoApi:getPowerClassPercent(idx)
            totalValue = totalValue + percent * totalPercent[idx]
            classData[2][idx]={percent,nil,{num}}
        end
    end
    return classData, totalValue
end

-- 获取间谍的所有战力百分比
function powerGuideVoApi:getSpyClassData(addContent)
    local classData = {getlocal("spy_title"),{},0}
    local totalValue = 0
    if addContent == true then
        local totalPercent = {0.4,0.6}
        local num = 2
        for idx=1,num,1 do
            local percent,num = spyVoApi:getPowerClassPercent(idx)
            totalValue = totalValue + percent * totalPercent[idx]
            classData[2][idx]={percent,nil,{num}}
        end
    end
    return classData, totalValue
end