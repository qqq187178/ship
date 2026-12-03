
--maxLevelTb:最大等级TB

playerVoApi={
maxLevelTb={},
-- 精英关卡（剧情战役）最大章节数:unlockElitepoint --超级武器开放部位:unlockSwParts(未使用，占位) --超级武器开启等级:unlockSwLevel（未使用，占位） --将领装备强化等级上限:unEquipLevel（未使用，占位） --配件科技的科技强化等级上限:unlockAccTechLvl --配件科技的触发技能等级上限:unlockAccSkillLvl
maxLevelKeyTb={"buildingMaxLevel","newTankBuilding","roleMaxLevel","unlockCheckpoint","allianceMaxLevel","techMaxLevel","unlockAllianceFuben","unlockTaskLevel","unlockAccParts","unlockEliteChallenge","unlockThroughLevel","maxVip","fukuangMax","unlockBuildForceIdStr","unlockTankShopIdStr","unlockAlienTech","unlockElitepoint","unlockSwParts","unlockSwLevel","unEquipLevel","unlockAccTechUpgradeLv","unlockAccTechSkillLv","unlockSequipColor4","unlockSequipColor5","pskillUpgrade4Lv","pskillUpgrade5Lv"},
rankList={},
rankIsOpen=1,

platformReward={},
worldLv=0, --新增世界等级
curWorldExp=0,--当前世界经验值
lastShowProtectTs=nil,--上一次通过跑马灯显示玩家保护罩信息的时间

age = nil,--玩家实名认证的年龄

initChatBox = false,--是否已经从本地初始化聊天框

redGiftTb = nil,--当前所有的红包集合
redGiftInitFlagTb = nil,--红包初始化集合
worldCupTimes = 0,--世界杯期间玩家登录后播放的烟花粒子次数(-1 直接结束)
worldCupTs = 0,--世界杯期间玩家登录后最近一次播放烟花粒子的时间
playerLastLevel=0,
playerTotalTroopNum = 0, -- 后端传的最大带兵量，防止前端数据延迟导致带兵量显示bug

usRebindStatus = nil, -- 北美迁移 账号重新绑定状态
}

function playerVoApi:getTodayFund( ... )
    return tonumber(playerVo.daily_dfund[1]) or 0
end

function playerVoApi:getTodatFundTime( ... )
    return playerVo.daily_dfund[2] or 0
end

function playerVoApi:getAllFund()
    return playerVo.daily_fund or 0
end

function playerVoApi:add(data)
    if self.playerLastLevel==0 then
        local lastLevelKey=self:getPlayerLastKey(data.uid)
        local lastLevel=CCUserDefault:sharedUserDefault():getIntegerForKey(lastLevelKey)
        if lastLevel==0 then
            self:setPlayerLastLevel(data.uid,data.level)
        else
            self.playerLastLevel=lastLevel
        end
    end

    return playerVo:initWithData(data)
end

function playerVoApi:getLuck()
    
    return playerVo.luck

end
function playerVoApi:getMaxLuck()
    if playerVoApi:getTroops()<playerVoApi:getMaxLvByKey("roleMaxLevel") then
       return playerCfg.commander_lucky_val[playerVoApi:getTroops()+1]
    else
       return playerCfg.commander_lucky_val[playerVoApi:getMaxLvByKey("roleMaxLevel")]
    end

end



function playerVoApi:getLogindate()--上一次登陆时间戳
    return tonumber(playerVo.logindate)
end

function playerVoApi:getIsBuyGrowingplan()--是否购买过成长计划
    return tonumber(playerVo.grow)
end
function playerVoApi:getGrowingPlanRewarded()--获取成长计划已领取的奖励
    return tonumber(playerVo.growrd)
end

function playerVoApi:getPlayerAid()  --获取公会id
    return tonumber(playerVo.aid)
end

function playerVoApi:getPlayerAname()
    return tostring(playerVo.allianceName)
end

function playerVoApi:getPlayerIsATag()  --获取公会id变化信息
    return tonumber(playerVo.isATag)
end
function playerVoApi:setPlayerAid(aid)  --获取公会id
    playerVo.aid=aid
    if chapterTaskVoApi then
        chapterTaskVoApi:addTaskProgressByType("jq11")
    end
end
function playerVoApi:setPlayerIsATag(isATag)  --获取公会id变化信息
    playerVo.isATag=isATag
end


function playerVoApi:getPlayerPower()  --获取玩家的战斗力
    return tonumber(playerVo.power)
end

function playerVoApi:setPlayerPower(power)
    if(playerVo)then
        playerVo.power=tonumber(power)
    end
end

function playerVoApi:getPlayerEnergycd()  --获取玩家能量cd时间
    return tonumber(playerVo.energycd)
end

function playerVoApi:getPlayerLevel()  --获取玩家等级
    --[[
    local sum=0
    --print("playerCfg.level_exps=",playerCfg.level_exps) 
    local lvCfg=Split(playerCfg.level_exps,",")
    local lv=0
    for i=1,60 do
        if tonumber(lvCfg[i])>self:getPlayerExp() then
             lv=i-1
             break;
        elseif tonumber(lvCfg[i])<=self:getPlayerExp() and i==playerVoApi:getMaxLvByKey("roleMaxLevel") then
            lv=playerVoApi:getMaxLvByKey("roleMaxLevel")
            break;
        end
    end
    return lv
    ]]
    if playerVo.level==nil then
        return 0
    end

    return tonumber(playerVo.level)
end

function playerVoApi:ifProtected()
    return  playerVo.protect>base.serverTime
end

function playerVoApi:getProtectEndTime()
     return playerVo.protect
end
function playerVoApi:getUid()

     return playerVo.uid
end

function playerVoApi:getPlayerExp()  --获取玩家经验
    return playerVo.exp
end

function playerVoApi:setPlayerName(name)  --设置玩家名称
    playerVo.name=name
end
function playerVoApi:getPlayerName()  --获取玩家名称
    return playerVo.name
end
function playerVoApi:getLvExp() --获取玩家当前经验和升级经验
    local maxLv=playerVoApi:getMaxLvByKey("roleMaxLevel")
    local lvCfg=Split(playerCfg.level_exps,",")
    local a,b=0,0
    if lvCfg then
        if lvCfg[maxLv] then
            a,b=lvCfg[maxLv]-lvCfg[maxLv-1],lvCfg[maxLv]-lvCfg[maxLv-1]
        end
        if lvCfg[playerVoApi:getPlayerLevel()] and lvCfg[playerVoApi:getPlayerLevel()+1] then
            if playerVoApi:getPlayerLevel()<maxLv then
                a=self:getPlayerExp()-lvCfg[playerVoApi:getPlayerLevel()]
                b=lvCfg[playerVoApi:getPlayerLevel()+1]-lvCfg[playerVoApi:getPlayerLevel()]
            end
        end
    end
    
    return FormatNumber(a),FormatNumber(b)
end
function playerVoApi:getLvPercent() --获取升级等级百分比

    
    local lvCfg=Split(playerCfg.level_exps,",")
    
    
    local percent=100;

    if playerVoApi:getPlayerLevel()<playerVoApi:getMaxLvByKey("roleMaxLevel") then

        local a=self:getPlayerExp()-lvCfg[playerVoApi:getPlayerLevel()]
        local b=lvCfg[playerVoApi:getPlayerLevel()+1]-lvCfg[playerVoApi:getPlayerLevel()]
        percent = math.floor(a*100/b)        
    end

    return percent
    
end

function playerVoApi:getEnergy() --获取能量
    return playerVo.energy
end

function playerVoApi:getEnergyPercent() --获取能量百分比
    return playerVo.energy/G_playerEnergyMax
end

function playerVoApi:getVipLevel() --获取Vip等级
    return playerVo.vip
end

function playerVoApi:getGold() --获取金币
    return playerVo.gold
end

function playerVoApi:setGold(gold) --设置金币
    playerVo.gold=gold
end

function playerVoApi:getGems()  --获取宝石数量
    return playerVo.gems
end

function playerVoApi:setGems(gemnum)  --设置宝石数量
    playerVo.gems=gemnum
end

function playerVoApi:getBuygems()  --获取购买宝石数量
    return playerVo.buygems
end

function playerVoApi:getVP() -- vip点数
    return playerVo.vipPoint
end

function playerVoApi:getVPDrawCanUse() -- vip抽奖能用的vip点数
    local gem4vipCfg=Split(playerCfg.gem4vip,",")
    local useVpNum = gem4vipCfg[SizeOfTable(gem4vipCfg)] - self:getBuygems()
    -- local useVpNum = gem4vipCfg[SizeOfTable(gem4vipCfg)]
    local canUseVPNum = math.max(self:getVP() - useVpNum, 0)

    return canUseVPNum
end

--获取VIP的成长值，由两部分组成，一部分是充值金币，还有一部分是VIP道具获得的VIP成长值
function playerVoApi:getVipExp()
    local buyGems=self:getBuygems()
    local point=playerVo.vipPoint
    local exp=buyGems+point
    return exp
end

function playerVoApi:getHonors() --声望值
    return playerVo.honors
end

function playerVoApi:getRank() --军衔
    return playerVo.rank
end

function playerVoApi:getMapX()

    return playerVo.mapx
end

function playerVoApi:getMapY()

    return playerVo.mapy
end

--获取军衔名称
--param rank: 要获取的军衔等级, 可以不传, 不传的时候默认为玩家自己的军衔
--return 军衔等级对应的名称
function playerVoApi:getRankName(rank)
    if(rank==nil)then
        rank=self:getRank()
    end
    return getlocal("military_rank_"..rank)
end

--获取军衔对应的图片名称
--param rank: 要获取图片的军衔等级
--return 军衔对应的图片名称, 可以不传, 不传的时候默认为玩家自己的军衔
function playerVoApi:getRankIconName(rank)
    if(rank==nil)then
        rank=self:getRank()
    end
    require "luascript/script/config/gameconfig/rankCfg"
    local cfg=rankCfg.rank[rank]
    if(cfg and cfg.icon)then
        return cfg.icon
    else
        return nil
    end
end

--获取到下一军衔所需要的等级和战功
--return 升级到下一军衔所需等级
--return 升级到下一军衔所需战功
function playerVoApi:getNextRankLvAndPoint()
    require "luascript/script/config/gameconfig/rankCfg"
    local cfg=rankCfg.rank[self:getRank()]
    local lv
    local point
    if(cfg and cfg.lv)then
        lv=cfg.lv
    else
        lv=0
    end
    if(cfg and cfg.point)then
        point=cfg.point
    else
        point=0
    end
    return lv,point
end

--获取军衔每日可领取声望
--param rank: 哪一级军衔
function playerVoApi:getRankDailyHonor(rank)
    require "luascript/script/config/gameconfig/rankCfg"
    local cfg=rankCfg.rank[rank]
    if(cfg and cfg.honorAdd)then
        return cfg.honorAdd
    else
        return 0
    end
end

function playerVoApi:getHonorMaxLv()
    local honorMaxLv = playerVoApi:getMaxLvByKey("roleMaxLevel")
    local addValue = strategyCenterVoApi:getAttributeValue(14)
    if addValue and addValue > 0 then
        honorMaxLv = honorMaxLv + addValue
    end
    return honorMaxLv
end

function playerVoApi:getHonorInfo(honors) --声望详细信息
    local curHonors=self:getHonors()
    if honors and tonumber(honors) then
        curHonors=tonumber(honors)
    end
    local honorCfg=Split(playerCfg.honors,",")
    local lv=0
    local cur=0
    local next=0
    local honorMaxLv = self:getHonorMaxLv()
    for i=1,honorMaxLv do
        if tonumber(honorCfg[i])>curHonors then
             lv=i-1
             cur=curHonors-honorCfg[i-1]
             next=honorCfg[i]-honorCfg[i-1]
             break
        elseif tonumber(honorCfg[i])==curHonors and i~=honorMaxLv then
             lv=i
             cur=curHonors-honorCfg[i]
             next=honorCfg[i+1]-honorCfg[i]
             break

        elseif tonumber(honorCfg[i])<=curHonors and i==honorMaxLv then
             lv=i
             cur=honorCfg[i]-honorCfg[i-1]
             next=honorCfg[i]-honorCfg[i-1]
             break
            
        end
    end
    return lv,cur,next
end



function playerVoApi:getTroopsLvNum() --人物等级带兵量
    local honorCfg=Split(playerCfg.troops,",")
    local num=honorCfg[self:getPlayerLevel()]
    --b62带兵量增加x（基础值+加成1+加成2+……）
    local buffNum=G_addBuff("b62") or 0
    return math.floor(num+buffNum)
end

function playerVoApi:getCredit() --荣誉
    return playerVo.credit
end
function playerVoApi:getTroops() --获取统御等级
    return playerVo.troops
end
function playerVoApi:getTroopsSuccessByLv(level) --获取某一统御升级成功几率
    local honorCfg=Split(playerCfg.commander_success,",")
    local per=0
    if honorCfg[level+1] and honorCfg[level+1]~="" then
       per=tonumber(honorCfg[level+1])/100
    end
    return per
end
function playerVoApi:getTroopsSuccess() --获取统御升级成功几率
    local honorCfg=Split(playerCfg.commander_success,",")
    local per=0
    if honorCfg[playerVoApi:getTroops()+1] and honorCfg[playerVoApi:getTroops()+1]~="" then
       per=tonumber(honorCfg[playerVoApi:getTroops()+1])/100
    end
    return per
end

function playerVoApi:getTroopsNum() --统御等级带兵量
    local honorCfg=Split(playerCfg.commander_troops,",")
    local num=0
    if self:getTroops()>0 then
        num=honorCfg[self:getTroops()]
    end
    return num
end
function playerVoApi:getTroopsNumByLv(level) --获取某一统御等级带兵量
    local honorCfg=Split(playerCfg.commander_troops,",")
    local num=0
    if level>0 then
        num=honorCfg[level]
    end
    return num
end
function playerVoApi:getNextTroopsNum() --下一级统御等级带兵量
    local honorCfg=Split(playerCfg.commander_troops,",")
    local cLv = self:getTroops() or 0 --当前统率等级
    local num=honorCfg[cLv+1]
    return num
end

--军衔所提供的带兵量加成
--param rank: 要获取带兵量的军衔, 可以为空, 为空时取玩家自己的军衔等级
function playerVoApi:getRankTroops(rank)
    if(rank==nil)then
        rank=self:getRank()
    end
    require "luascript/script/config/gameconfig/rankCfg"
    local cfg=rankCfg.rank[rank]
    if(cfg and cfg.troops)then
        return cfg.troops
    else
        return 0
    end
end

--军衔所提供的属性加成
--param rank: 要获取加成的军衔, 可以为空, 为空时取玩家自己的军衔等级
--return: 一个table, 是各个属性的加成值, 第一个元素表示攻击加成百分比, 第二个元素表示血量加成的百分比
function playerVoApi:getRankAttAdd(rank)
    if(rank==nil)then
        rank=self:getRank()
    end
    require "luascript/script/config/gameconfig/rankCfg"
    local cfg=rankCfg.rank[rank]
    if(cfg and cfg.attAdd)then
        return cfg.attAdd
    else
        return {0,0}
    end
end

--获取除了基础带兵量之外的其他额外带兵量加成
-- bType:战场类型，个人跨服战和世界争霸会传此参数
function playerVoApi:getExtraTroopsNum(bType,justBase,excludeAirship)
    if justBase == nil then
        justBase = false--默认包括超级装备增加带兵量
    end
    local leaderTroops=tonumber(self:getTroopsNum())
    local rankTroops=tonumber(self:getRankTroops())
    -- 繁荣度提升的带兵量
    local boomTroops = 0
    -- 判断开关
    if base.switchBoom==1 and base.boomTroops==1 then
        boomTroops = tonumber(boomVoApi:getTroopsAdd())
    end
    -- 超级武器加带兵量
    local equipTroopsAdd = 0
    if base.superEquipSwitch==1 and justBase == false then
        local equipId = superEquipVoApi:getTmpEquip(bType)
        if equipId~=nil then
            equipTroopsAdd = superEquipVoApi:getTroopsAddById(equipId)
        end
    end

    local warStatueTroopsAdd=0 --战争塑像的加成
    if base.warStatueSwitch == 1 then
        warStatueTroopsAdd = warStatueVoApi:getTroopsAdd()
    end

    -- 海兵方阵套装加带兵量
    local armorTroopsAdd = 0
    if armorMatrixVoApi:checkArmorShopOpen()==true then
        armorTroopsAdd = armorMatrixVoApi:getSuitAddTroopNum()
    end

    -- 异星战略加带兵量
    local alienArmsTroopNum = 0
    if alienArmsVoApi:isOpen()==true then
        alienArmsTroopNum = alienArmsVoApi:getAddTroopsNum()
    end
    local tacticalAdd = 0
    if tacticalVoApi:isOpen() == 1 then
        tacticalAdd = tacticalVoApi:getTroopsAdd()
    end
    local championshipTroopsAdd = 0
    if bType and (bType==45 or bType==46) then --军团锦标赛可以购买带兵量，所以得特殊
        if championshipWarVoApi:isOpen()==1 then
            championshipTroopsAdd=championshipWarVoApi:getTroopsAdd()
        end
    end
    local baseSkin = 0--皮肤拥有的带兵量
    if base.baseSkinSwitch2 == 1 then
        baseSkin = baseSkinVoApi:getTroopsAdd()
    end

    local baseWall = 0--围墙拥有的带兵量
    if base.baseWallSwitch == 1 then
        baseWall = baseWallVoApi:getTroopsAdd()
    end
    
    local reactorTroops = 0 -- 配件反应堆共振增加的带兵量
    if reactorVoApi:isOpen() == true then
        reactorTroops = reactorVoApi:getShakeAddTroops()
    end

    local zjgxAddTroop = 0 -- 战机革新增加临时带兵量
    if planeZjgxVoApi:isSkillTreeSystemOpen() == true then
        zjgxAddTroop = planeZjgxVoApi:getZjgxAddTroops()
    end
    
    -- 飞艇增加临时带兵量
    local airShipAddTroop = 0
    if warAirShipVoApi:checkSysOpen() == true and excludeAirship ~= true then
        local airshipID = warAirShipTroopsVoApi:getTempAirShipId(bType)
        airShipAddTroop = warAirShipVoApi:getTroopsAddById(airshipID, "add")
    end

    -- 军阵增加的带兵量
    local junzhenAddTroops = 0
    if armyFormationVoApi:checkSysOpen() == true then
        junzhenAddTroops = armyFormationVoApi:getAddTroopsNum()
    end
 
    -- 王者之争科技加带兵量
    local kingBattleAddTroops = 0
    if kingBattleVoApi:isOpen() == true then
        kingBattleAddTroops = kingBattleVoApi:getTechAddTroopNum(bType)
    end

    local mechaAddTroops = 0
    if mechaVoApi:checkOpen() then
        local mechaId = mechaTroopsVoApi:getTempMechaId(bType)
        mechaAddTroops = mechaVoApi:getMechaAddTroopNum(mechaId)
    end

    -- 天梯科技增加的带兵量
    local warTechAddTroop = 0
    if warTechVoApi:checkOpen(false) == true and justBase ~= true then
        local attTb, addN = warTechVoApi:getAttTb(bType)
        warTechAddTroop = addN
    end

    -- 舰队编制
    local sfAddTroop = 0
    if shipFormationVoApi:isCanEnter(false) == true then
        sfAddTroop = shipFormationVoApi:getTroopsAdd()
    end

    -- 军装形象
    local amAdd = 0
    if armyUniformVoApi:checkOpen(false) then
        local attTb=armyUniformVoApi:getPlayerPhotoAttr() or {}
        amAdd = attTb.add or 0
    end

    local warLandTroopsAdd = 0
    if warLandVoApi:checkOpen() == true then
        warLandTroopsAdd = warLandVoApi:getTroopsAdd()
    end

    local extra=leaderTroops+rankTroops+boomTroops+equipTroopsAdd+warStatueTroopsAdd+armorTroopsAdd+tacticalAdd+alienArmsTroopNum+championshipTroopsAdd+baseSkin+reactorTroops+zjgxAddTroop+airShipAddTroop+junzhenAddTroops+baseWall+mechaAddTroops+warTechAddTroop+kingBattleAddTroops+sfAddTroop+amAdd+warLandTroopsAdd

    if base.zjtz == 1 then
        local x, x2, x3, addNum = zjtzVoApi:getQd_gz()
        extra = extra + addNum
    end
    return extra
end
-- 总带兵量
-- bType:战场类型，个人跨服战和世界争霸会传此参数
function playerVoApi:getTotalTroops(bType,justBase, excludeAirship) 
    if bType==G_FIGHT_TYPE_LLDJ then
        return acLldjVoApi:getTotalTroops()
    end
    local basicNum=tonumber(self:getTroopsLvNum())
    local extraNum=self:getExtraTroopsNum(bType,justBase,excludeAirship)
    local total=basicNum+extraNum
    -- vip带兵量加成
    total = total + self:getVipAddTroopNum()

    if self.playerTotalTroopNum and self.playerTotalTroopNum > 0 then
        total = math.max(total, self.playerTotalTroopNum)
    end
    if bType and bType > 1000 then -- type>1000为展示其它玩家的部队详情，不需要带兵量限制
        total = 999999
    end
    if armyGatherVoApi:getTroopNumType() then -- 集结队伍增加带兵数 1=队长 2=队员
        total = total + domainTechVoApi:getGatherAddTroopNum(armyGatherVoApi:getTroopNumType())
    end

    return total
end

function playerVoApi:getR1()
    return playerVo.r1
end
function playerVoApi:getR2()
    return playerVo.r2
end
function playerVoApi:getR3()
    return playerVo.r3
end
function playerVoApi:getR4()
    return playerVo.r4
end

function playerVoApi:getResByType(type)
    return playerVo[type]
end

--取出建筑队列
function playerVoApi:getBuildingSlotNum()
    return playerVo.buildingSlotNum
end

function playerVoApi:getWorkShopSlotNum()
    return playerVo.workShopSlotNum
end

function playerVoApi:useResource(r1,r2,r3,r4,gold,gems)
   
    playerVo.r1=playerVo.r1-r1
    playerVo.r2=playerVo.r2-r2
    playerVo.r3=playerVo.r3-r3
    playerVo.r4=playerVo.r4-r4
    playerVo.gems=playerVo.gems-gems
    playerVo.gold=playerVo.gold-gold
end

-- 更新资源数量
function playerVoApi:costResource(costTb)
    if costTb ~= nil then
        if costTb.r1 then
            playerVo.r1=playerVo.r1-costTb.r1
        end
        if costTb.r2 then
            playerVo.r2=playerVo.r2-costTb.r2
        end
        if costTb.r3 then
            playerVo.r3=playerVo.r3-costTb.r3
        end
        if costTb.r4 then
            playerVo.r4=playerVo.r4-costTb.r4
        end
        if costTb.gems then
            self:setGems(playerVo.gems-costTb.gems)
        end
    end

end

function playerVoApi:produceResource(time) --生产资源
    for i=1,5 do
        local totalSpeed,totalCapacity=buildingVoApi:getTotalProduceSpeedAndCapacityByBType(i)
        local produceCount=math.floor((totalSpeed/60)*time)
        if i==5 then
            if (playerVo.gold+produceCount)<=totalCapacity then
                 playerVo.gold=playerVo.gold+produceCount
            end
        else
            if (playerVo["r"..tostring(i)]+produceCount)<=totalCapacity then
                 playerVo["r"..tostring(i)]=playerVo["r"..tostring(i)]+produceCount
            end
        end
    end
end

function playerVoApi:setBasePos(x,y)
    playerVo.mapx=x
    playerVo.mapy=y
end

function playerVoApi:getTutorial()
    return playerVo.tutorial
end

function playerVoApi:setTutorial(tutorial)
    playerVo.tutorial=tutorial
end

function playerVoApi:getPic(needTs)
    local photo
    local photoTs = 0
    if playerVo.pic and playerVo.pic~="" then
        local photoCfg = self:getPhotoCfgById("p"..playerVo.pic)
        if photoCfg and photoCfg.prop then
            local limitTs = self:getPropServerLimitTs("p"..playerVo.pic)
            if limitTs == 0 or (limitTs > 0 and base.serverTime < limitTs) then
                photo = playerVo.pic
                photoTs = limitTs
            end
        else
            photo = playerVo.pic
            photoTs = 0
        end
    end
    if photo == nil then
        photo = tonumber(RemoveFirstChar(self:getDefaultPic(1)))
        photoTs = 0
    end

    if needTs == nil then
        return photo
    end
    return photo,photoTs
end

function playerVoApi:isGuest()
    return playerVo.isGuest
end
function playerVoApi:setIsGuest(flag)
    playerVo.isGuest=flag
end 

function playerVoApi:getMapOldPoint()

    return playerVo.oldmapx,playerVo.oldmapy
end

function playerVoApi:getRegdate()
    return (playerVo.regdate==nil and 0 or playerVo.regdate)
end

function playerVoApi:setValue(key,value)
    if playerVo[key] then
        playerVo[key]=value
    end
end

--获取用户的平台信息(FB picture, name, and so on)
function playerVoApi:getPlatformInfo(params,callback)
    self.getPlatformInfoCallback=callback
    if(playerVo.platformInfo~=nil)then
        if(callback~=nil)then
            callback(playerVo.platformInfo)
        end
        do return end
    end
    local tmpTb={}
    tmpTb["action"]="getmyplatforminfo"
    if(params~=nil)then
        tmpTb["parms"]=params
    else
        tmpTb["parms"]={}
    end
    local cjson = G_Json.encode(tmpTb)
    G_accessCPlusFunction(cjson)
end

function playerVoApi:onGetPlatformInfo(data)
    playerVo.platformInfo=data
    if(self.getPlatformInfoCallback~=nil)then
        self.getPlatformInfoCallback(playerVo.platformInfo)
    end
end

function playerVoApi:isPlayerLevelUpgrade()
    if playerVo.isLevelUpgrade~=nil and playerVo.isLevelUpgrade==true then
          if battleScene and battleScene.isBattleing==true and battleScene.isBattleEnd==false then
                do
                    return false
                end
          end
          playerVo.isLevelUpgrade=false
            return true
    end
    return false
end
function playerVoApi:clearAllianceData()--清空数据
    playerVo.aid=0
    playerVo.isATag=0
end
function playerVoApi:dispose()--清空数据
    playerVo.level=nil
    self:clearAllianceData()
end

function playerVoApi:checkIfGetAllOnlinePackage()
    if playerVo.onlinePackage < 0 or playerVo.onlinePackage >= SizeOfTable(playerCfg.onlinePackage) then
        return true -- 所有奖励都已经领取
    end
    return false
end

-- 得到当前阶段在线礼包需要的在线时间
function playerVoApi:getOnLinePackageNeedTime()
    if self:checkIfGetAllOnlinePackage() == true then
        return -1
    end

    return playerCfg.onlinePackage[playerVo.onlinePackage + 1].t
end

-- 增加用户的在线时间(num 增加额度)
function playerVoApi:addOnlineTime(num)
    if self:checkIfGetAllOnlinePackage() == true then
        do
            return
        end
    end

    local zoneId=tostring(base.curZoneID)
    local gameUid=tostring(playerVoApi:getUid())
    local key = G_local_onlinePackage..zoneId..gameUid
    local t = playerVo.onlineTime

    if t ~= -1 then
        t = t + num
    else
        local settingsValue = CCUserDefault:sharedUserDefault():getStringForKey(key)

        if settingsValue ~= nil and settingsValue ~= "" then
           t = tonumber(settingsValue) + num
        else
            --[[修改]]
            if playerVo.olt ~= nil then
                t = playerVo.olt
            else
                t = num
            end
        end
    end

    if t >= playerCfg.onlinePackage[playerVo.onlinePackage + 1].t then
        -- 领奖时间到
        t = playerCfg.onlinePackage[playerVo.onlinePackage + 1].t
    end

    if t < 0 then
        t = 0
    end
    playerVo:updateOnlineTime(t)

    CCUserDefault:sharedUserDefault():setStringForKey(key,t)
    CCUserDefault:sharedUserDefault():flush()
end

-- 获取玩家该阶段的在线时长
function playerVoApi:getOnlineTime()
    local t = playerVo.onlineTime
    if t ~= nil and t > 0 then
        return tonumber(t)
    end
    return 0
end

-- 获得用户距离领奖所需在线时间的倒计时间
function playerVoApi:getLastNeedOnlineTime()
    if self:checkIfGetAllOnlinePackage() == true then
        return -1  -- 已领取完
    end
    local t = self:getOnLinePackageNeedTime() - self:getOnlineTime()
    if t > 0 then
        return t
    end
    return 0 -- 可领取
end

function playerVoApi:getOnlineAward()
    if self:checkIfGetAllOnlinePackage() == false then
        return playerCfg.onlinePackage[playerVo.onlinePackage + 1].award
    end
    return nil
end

function playerVoApi:afterGetOnlinePackageAward()
    playerVo:afterGetOnlinePackageAward()
    local zoneId=tostring(base.curZoneID)
    local gameUid=tostring(playerVoApi:getUid())
    local key = G_local_onlinePackage..zoneId..gameUid
    CCUserDefault:sharedUserDefault():setStringForKey(key,0)
    CCUserDefault:sharedUserDefault():flush()
end

function playerVoApi:addOnlineTimeAfterTick()
    if newGuidMgr:isNewGuiding() == true  or base.ifOnlinePackageOpen==0 or  playerVoApi:checkIfGetAllOnlinePackage() == true then -- 新手引导完成命名后才可以开始计时
        return
    end
    local lastAddTime = playerVo:getLastAddTime()
    if lastAddTime==-1 then
        playerVo:setLastAddTime(base.serverTime)
    end
    if lastAddTime ~= nil and lastAddTime > 0 then
        local addTime = base.serverTime - lastAddTime
        if addTime > 0 and addTime < 5 then
            self:addOnlineTime(addTime) 
        end
    end
    playerVo:setLastAddTime(base.serverTime)
end

--设置对应key的最大等级
function playerVoApi:setMaxLvByKey(lv,key)
    self.maxLevelTb[key]=lv
    
    if key=="unlockAccParts" then
        accessoryCfg.unLockPart=tonumber(lv)
    end

end

--取出对应key的最大等级
function playerVoApi:getMaxLvByKey(key)
    return self.maxLevelTb[key]
end

--显示战力引导面板
--param layerNum 面板要显示在哪个layerNum上
function playerVoApi:showPowerGuideDialog(layerNum,classIndex,callback)
    if base.powerGuide2017 == 1 then
        local function realShow()
            if callback then
                callback()
            end
            require "luascript/script/game/scene/gamedialog/playerDialog/powerGuideNewDialog"
            local dialog=powerGuideNewDialog:new(classIndex)
            local layer=dialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("powerGuide_title"),true,layerNum)
            sceneGame:addChild(layer,layerNum)
        end

        local function getDataSuccess(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData and sData.data then
                    local data = sData.data

                    if data.fcr then
                        require "luascript/script/game/gamemodel/player/powerGuideVoApi"
                        powerGuideVoApi:setFcRank(data.fcr)
                    end

                    if data.accessory and data.accessory.used and accessoryVoApi then
                        accessoryVoApi:refreshEquipData(data.accessory.used)
                    end
                    if data.equip and data.equip.info and heroEquipVoApi then
                        heroEquipVoApi:formatInfoData(data.equip.info)
                    end
                    if data.armor and data.armor.used and data.armor.info and armorMatrixVoApi then--armor.used + armor.info
                        armorMatrixVoApi:setPartArmorData(data.armor)
                    end
                    if data.alien and data.alien.used and data.alien.info and alienTechVoApi then
                        alienTechVoApi:setPartTechData(data.alien)
                    end
                    realShow()
                end
            end
        end
        local modelTb = {}--1accessory 2equip 3armor 4alien 5medal 6dockRefit
        local playerLv=playerVoApi:getPlayerLevel()
        if base.ifAccessoryOpen==1 and playerLv >=8 and (accessoryVoApi.dataNeedRefresh)then
            table.insert(modelTb,1)
        end

        local equipOpenLv=base.heroEquipOpenLv or 30
        if base.he==1 and playerLv>=equipOpenLv then
            if heroEquipVoApi and heroEquipVoApi.ifNeedSendRequest == true then
               table.insert(modelTb,2)
            end
        end
        if base.armor == 1 and armorMatrixVoApi then
            local limitLv = armorMatrixVoApi:getPermitLevel()
            if limitLv and playerLv>= limitLv and armorMatrixVoApi:getArmorMatrixInfo() == nil then
                table.insert(modelTb,3)
            end
        end

        if base.alien==1 and base.richMineOpen==1 then
            if playerLv>=alienTechCfg.openlevel then
                if alienTechVoApi and alienTechVoApi:getFlag() == -1 then
                    table.insert(modelTb,4)
                end
            end
        end
        if medalVoApi:isOpenMedal() == 1 and medalVoApi:checkIfHadData() == false then
            table.insert(modelTb,5)--指挥官徽章数据
        end
        if dockRefitVoApi:checkOpen() then
            table.insert(modelTb,6)--船坞改造厂 武器数据
        end 
        socketHelper:getDataForpowerGuide(modelTb,getDataSuccess)
    else
        local function realShow()
            require "luascript/script/game/scene/gamedialog/playerDialog/powerGuideDialog"
            local dialog=powerGuideDialog:new()
            local layer=dialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("powerGuide_title"),true,layerNum)
            sceneGame:addChild(layer,layerNum)
        end
        if base.ifAccessoryOpen==1 and (accessoryVoApi.dataNeedRefresh)then
            accessoryVoApi:refreshData(realShow)
        else
            realShow()
        end
    end
end

--用户的战功
function playerVoApi:getRankPoint()
    return playerVo.rankPoint
end

--用户今日获得的战功
function playerVoApi:getTodayRankPoint()
    return playerVo.dailyRankPoint
end

--跨服战排名
function playerVoApi:getServerWarRank()
    return playerVo.serverWarRank
end
function playerVoApi:setServerWarRank(serverWarRank)
    playerVo.serverWarRank=serverWarRank
end

--跨服战排名称号持续时间
function playerVoApi:getServerWarRankStartTime()
    return playerVo.serverWarRankStartTime
end
function playerVoApi:setServerWarRankStartTime(serverWarRankStartTime)
    playerVo.serverWarRankStartTime=serverWarRankStartTime
end

--军团跨服战id
function playerVoApi:getServerWarTeamId()
    return playerVo.bid
end
--军团跨服战携带资金，提取资金用
function playerVoApi:getServerWarTeamUsegems()
    return playerVo.usegems
end
function playerVoApi:setServerWarTeamUsegems(usegems)
    playerVo.usegems=usegems
end

--本服购买金币的总金额
function playerVoApi:getbuycost()
    return playerVo.cost==nil and 0 or playerVo.cost
end
--本服购买金币的次数
function playerVoApi:getbuyn()
    return playerVo.buyn==nil and 0 or playerVo.buyn
end

--本服最后一次购买金币的时间
function playerVoApi:getbuyts()
    return playerVo.buyts==nil and 0 or playerVo.buyts
end


function playerVoApi:getPlatformCanReward()
    return self.platformReward
end
function playerVoApi:setPlatformCanReward(reward)
    self.platformReward=reward
end
function playerVoApi:addPlatformCanRewardByID(rewardid,taskid)
    if self.platformReward then
        for k,v in pairs(self.platformReward) do
            if v and v[1] and v[1] == rewardid and v[2] and v[2]==taskid then
                table.remove(self.platformReward, k)
            end
        end
    end
end

function playerVoApi:getRpCoin()
    return playerVo.rpCoin
end

function playerVoApi:setRpCoin(num)
    playerVo.rpCoin=num
end

function playerVoApi:getQQ()
    return playerVo.qq
end

function playerVoApi:setQQ(flag)
     playerVo.qq=flag
end


function playerVoApi:clear()
    playerVo.serverWarRank=0
    playerVo.serverWarRankStartTime=0
    playerVo.bid=nil
    playerVo.usegems=nil
    playerVoApi.rankIsOpen=1

    -- 玩家世界坐标
    playerVo.startPosition=nil

    playerVo.pic = nil
    playerVo.pic2 = nil
    playerVo.piclist2 = nil

    playerVo.nameChangedCD = nil
    self.platformReward={}

    self.worldLv=0
    self.curWorldExp=0
    self.age = nil
    self.initChatBox = false
    self.redGiftTb = nil
    self.redGiftInitFlagTb = nil
    self.worldCupTimes = 0
    self.worldCupTs = 0
    self.playerLastLevel=0
    self.playerTotalTroopNum = 0
end

-- award:转换前的奖励 tipReward:转换后的奖励
function  playerVoApi:getTrueReward(award)
    local playerHonors =self:getHonors() --用户当前的总声望值
    local maxLevel =self:getMaxLvByKey("roleMaxLevel") --当前服 最大等级
    local honTb =Split(playerCfg.honors,",")
    local maxHonors =honTb[maxLevel] --当前服 最大声望值
    local expTb =Split(playerCfg.level_exps,",")
    local maxExp = expTb[maxLevel] --当前服 最大经验值
    local playerExp = self:getPlayerExp() --用户当前的经验值


    local tipReward={}
    for k,v in pairs(award) do
        if v.name ==getlocal("honor") and base.isConvertGems==1 and tonumber(playerHonors) >=tonumber(maxHonors) then
            local numGold = self:convertGems(2,v.num)
            local tipFlag=false
            for kk,vv in pairs(tipReward) do
                if vv.type=="u" and vv.key=="gold" then
                vv.num=vv.num+numGold
                tipFlag=true
                end
            end
            if tipFlag==false then
                local name,pic,desc,id,index,eType,equipId,bgname = getItem("gold","u")
                local num=numGold
                local awardItem={type="u",key="gold",pic=pic,name=name,num=num,desc=desc,id=id,bgname=bgname}
                table.insert(tipReward,awardItem)
            end
        elseif v.name ==getlocal("sample_general_exp") and base.isConvertGems==1 and tonumber(playerExp) >=tonumber(maxExp) then
            local numGold = self:convertGems(1,v.num)
            local tipFlag=false
            for kk,vv in pairs(tipReward) do
                if vv.type=="u" and vv.key=="gold" then
                vv.num=vv.num+numGold
                tipFlag=true
                end
            end
            if tipFlag==false then
                local name,pic,desc,id,index,eType,equipId,bgname = getItem("gold","u")
                local num=numGold
                local awardItem={type="u",key="gold",pic=pic,name=name,num=num,desc=desc,id=id,bgname=bgname}
                table.insert(tipReward,awardItem)
            end
        else
            table.insert(tipReward,G_clone(v))
        end
    end
    return tipReward
end

--获取玩家头像框和挂饰信息
function playerVoApi:getPicOther()
    local photoTb = {}
    local photoTsTb = {}
    if playerVo.pic2 then
        if self.initChatBox ~= true then
            local dataKey = "chatBox"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
            local keyValue = CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
            if keyValue and keyValue ~= "" then
                playerVo.pic2[3] = keyValue
            end
        end

        for i = 1,3 do
            local ID = playerVo.pic2[i]
            if ID then
                local photoBoxCfg = self:getPhotoCfgById(ID)
                local limitTs
                local pid
                if photoBoxCfg and photoBoxCfg.prop then
                    limitTs = self:getPropServerLimitTs(ID)
                    if limitTs == 0 or (limitTs > 0 and base.serverTime < limitTs) then
                        pid = ID
                    end
                else
                    limitTs = 0
                    pid = ID
                end
                photoTb[i] = pid
                photoTsTb[i] = limitTs
            end
        end
    end
    return photoTb,photoTsTb
end

function playerVoApi:getDefaultPic(pType)
    if pType == 1 then
        return "p1"
    elseif pType == 2 then
        return "b1"  
    elseif pType == 3 then
        return "a1"  
    elseif pType == 4 then
        return "e1"
    end
    return nil
end


function playerVoApi:getPlayerPhotoSpById(id,clickCallBack,isGray)
    id = (tonumber(id) or tonumber(RemoveFirstChar(id)))
    if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/hero_icon_ar.plist")
    end
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons1.plist")--英雄头像
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons2.plist")
    require "luascript/script/config/gameconfig/playerPhotoCfg"
    self:filterPhoto()
    if id ==nil then
        id = "1"
    end
    local cfg = playerPhotoCfg["p"..id]
    if cfg == nil then
        cfg = playerPhotoCfg["p1"]
    end

    local photoSp
    if clickCallBack ~= nil then
        photoSp = LuaCCSprite:createWithSpriteFrameName(cfg.icon,clickCallBack)
    elseif isGray == true then
        photoSp = GraySprite:createWithSpriteFrameName(cfg.icon)
    else
        photoSp = CCSprite:createWithSpriteFrameName(cfg.icon)
    end
    if cfg.particle ~= nil and photoSp and isGray ~= true then
        local addParticle = CCParticleSystemQuad:create("public/player/"..cfg.particle..".plist")
        addParticle:setPositionType(kCCPositionTypeFree)
        addParticle:setPosition(getCenterPoint(photoSp))
        local clipper=CCClippingNode:create(CCDrawNode:getAPolygon(CCSizeMake(photoSp:getContentSize().width - 10,photoSp:getContentSize().height - 10),1,1))
        clipper:setPosition(ccp(5,5))
        clipper:addChild(addParticle)
        photoSp:addChild(clipper)
    end
    -- 加动画的
    self:addPhotoEff(photoSp, "p"..id)
    return photoSp
end

-- photoId -- 格式 "p"..n ; effId -- 头像id; ptb -- 其他需要扩展的参数
function playerVoApi:addPhotoEff(parent, photoId, ptb)
    local cfg = playerPhotoCfg[photoId]
    if cfg == nil then
        cfg = playerPhotoCfg["p1"]
    end
    local effId = cfg.effect
    if effId == 1 then
        -- 机甲动画
        local sp1 = CCSprite:createWithSpriteFrameName("playerPhoto_eff"..cfg.effect.."_1_0.png")
        sp1:setPosition(getCenterPoint(parent))
        parent:addChild(sp1, 1)

        local seq1 = G_getImageSequenceAnimate("playerPhoto_eff"..cfg.effect.."_1_", 0, 9, 0.1)
        local seq2 = G_getImageSequenceAnimate("playerPhoto_eff"..cfg.effect.."_1_", 9, 9, 1)
        local seq3 = G_getImageSequenceAnimate("playerPhoto_eff"..cfg.effect.."_1_", 9, 18, 0.1)
        local seq4 = G_getImageSequenceAnimate("playerPhoto_eff"..cfg.effect.."_1_", 0, 0, 2)
        sp1:runAction(CCRepeatForever:create(G_getActionSequence({seq1, seq2, seq3, seq4})))

        -- 身体glow
        G_addOneEff(parent, getCenterPoint(parent), 9, "playerPhoto_eff1_glow_", {startIdx=0,anchorCcp=ccp(0.5, 0.5),delay=0.1,childNum=2,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        -- 头部glow
        local sp2 = CCSprite:createWithSpriteFrameName("playerPhoto_eff1_glow2_0.png")
        sp2:setAnchorPoint(ccp(0.5, 0.5))
        sp2:setPosition(getCenterPoint(parent))
        parent:addChild(sp2, 3)
        G_setBlendFunc(sp2, GL_SRC_ALPHA, GL_ONE)

        local seq1_sp2 = G_getImageSequenceAnimate("playerPhoto_eff1_glow2_", 0, 2, 0.1)
        local seq2_sp2 = G_getImageSequenceAnimate("playerPhoto_eff1_glow2_", 0, 9, 0.1)
        local seq3_sp2 = G_getImageSequenceAnimate("playerPhoto_eff1_glow2_", 0, 9, 0.1)

        local function showGlow()
            sp2:setOpacity(255)
        end
        sp2:runAction(CCRepeatForever:create(G_getActionSequence({G_getActionSpawn({seq1_sp2, CCFadeOut:create(0.3)}), CCDelayTime:create(2.7), CCCallFunc:create(showGlow), seq2_sp2, seq3_sp2})))
        
    end
end

--是否是当前推出的新头像
function playerVoApi:checkIfIsNewByID(pid)
    local pType = string.sub(pid,1,1)
    if pType == "p" then
        if playerPhotoCfg[pid] and playerPhotoCfg[pid].isNew == true then
            return true
        end
    end
    return false
end

function playerVoApi:filterPhoto()
    --2周年头像
    if G_is3KwanPlat() then
        --如果是国内
        if playerPhotoCfg.p207==nil then
            --中文版添加
            playerPhotoCfg.p207={index=3,prop = "p4748",icon = "hero_icon_134.png"}
        end
    elseif playerPhotoCfg.p208==nil then
        --除国内用英文版
        playerPhotoCfg.p208={index=4,prop = "p4749",icon = "hero_icon_135.png"}
    end

    --3周年头像
    -- if G_is3KwanPlat() then
    --     playerPhotoCfg.p216={prop = "p4772",icon = "playerPhoto_p216.png",isNew = true}
    -- else
    --     playerPhotoCfg.p216={prop = "p4772",icon = "playerPhoto_p216_1.png",isNew = true}
    -- end

    if G_isGermony() then
        playerPhotoCfg.p218={prop = "p4775",icon = "playerPhoto_p218.png",isNew = true}
    end
end

function playerVoApi:getPhotoCfgByType(type)
    require "luascript/script/config/gameconfig/playerPhotoCfg"
    self:filterPhoto()
    local photoCfg = {}
    for k,v in pairs(playerPhotoCfg) do
        if v and v[type] ~= nil then
                local id = tonumber(RemoveFirstChar(k))
                if (id > 100 and base.truepic == 1) or (id < 100) or (id > 200) then
                    -- 有些头像只在国内显示，有些只在国外展示，加个过滤 isShow是nil的话就都展示
                    if (G_isZhCNorZhTW() ~= true and v.isShow == 2) or (G_isZhCNorZhTW() == true and v.isShow == 1) or v.isShow == nil then
                        if type == "level" and v[type] <= playerVoApi:getMaxLvByKey("roleMaxLevel") then
                            v.id = k
                            table.insert(photoCfg,v)
                        elseif type == "vip" and v[type] <= playerVoApi:getMaxLvByKey("maxVip") then
                            v.id = k
                            table.insert(photoCfg,v)
                        elseif type ~= "level" and type ~= "vip" then
                            v.id = k
                            table.insert(photoCfg,v)
                        end
                    elseif v.isShow == 3 then -- 解锁才展示
                        if self:checkIfLockById(k) then
                            v.id = k
                            table.insert(photoCfg,v)
                        end
                    end
                end
        end
    end
    -- 角色等级和vip等级还需要进行排序
    if type == "level" or type == "vip" then
        local function sortFunc(a,b)
            if self:checkIfLockById(a.id) == true and  self:checkIfLockById(b.id) == false then
                return true
            elseif self:checkIfLockById(a.id) == false and  self:checkIfLockById(b.id) == true then
                return false
            end
            if a[type] == b[type] then
                return tonumber(RemoveFirstChar(a.id)) < tonumber(RemoveFirstChar(b.id))
            else
                return a[type]<b[type]
            end
        end
        table.sort(photoCfg,sortFunc)
    else
        local function sortFunc(a,b)
            if self:checkIfLockById(a.id) == true and  self:checkIfLockById(b.id) == false then
                return true
            elseif self:checkIfLockById(a.id) == false and  self:checkIfLockById(b.id) == true then
                return false
            end
            --如果有index的话排序
            if a.index and b.index==nil then
                return true
            elseif a.index==nil and b.index then
                return false
            end
            if a.index and b.index then
                return a.index > b.index
            else
                return tonumber(RemoveFirstChar(a.id)) < tonumber(RemoveFirstChar(b.id))
            end
        end
        table.sort(photoCfg,sortFunc)
    end
    return photoCfg
end

function playerVoApi:getPhotoOtherCfgByType(classType)
    require "luascript/script/config/gameconfig/playerPhotoOtherCfg"
    local ppOCfg
    local photoCfg = {}
    if classType == 1 then
        ppOCfg = playerPhotoOtherCfg.box
    elseif classType == 2 then
        ppOCfg = playerPhotoOtherCfg.add
    elseif classType == 3 then
        ppOCfg = playerPhotoOtherCfg.bubble    
    end
    
    if ppOCfg then
        for k,v in pairs(ppOCfg) do
            if (G_isZhCNorZhTW() ~= true and v.isShow == 2) or (G_isZhCNorZhTW() == true and v.isShow == 1) or v.isShow == nil then
                v.id = k
                if classType == 3 then
                    if v.icon == nil then
                        v.icon = "playerPhoto_"..v.id.."l.png"
                    elseif v.icon ~= "" then
                        local start = string.find(v.icon,".png")
                        if start == nil then
                            v.icon = v.icon.."l.png"
                        end
                    end
                end
    
                if v.icon == nil then
                    v.icon = "playerPhoto_"..v.id..".png"
                end
                if v.old ~= nil then
                    if photoCfg[1] == nil then
                        photoCfg[1] = {}
                    end
                    table.insert(photoCfg[1],v)
                elseif v.level ~= nil and tonumber(v.level) <= playerVoApi:getMaxLvByKey("roleMaxLevel") then
                    if photoCfg[2] == nil then
                        photoCfg[2] = {}
                    end
                    table.insert(photoCfg[2],v)
                elseif v.vip ~= nil and tonumber(v.vip) <= playerVoApi:getMaxLvByKey("maxVip") then
                    if photoCfg[3] == nil then
                        photoCfg[3] = {}
                    end
                    table.insert(photoCfg[3],v)
                elseif v.prop ~= nil then
                   --[[ if v.prop == "p5860" then
                        if G_isTWPlat()== true or G_is3KwanPlat2()==true then
                            if photoCfg[4] == nil then
                                photoCfg[4] = {}
                            end
                            table.insert(photoCfg[4],v)
                        end
                    else --]]
                        if photoCfg[4] == nil then
                            photoCfg[4] = {}
                        end
                        table.insert(photoCfg[4],v)
                    --end
                end
            end
        end

        local function sortFunc(a,b)
            if self:checkIfLockById(a.id) == true and  self:checkIfLockById(b.id) == false then
                return true
            elseif self:checkIfLockById(a.id) == false and  self:checkIfLockById(b.id) == true then
                return false
            end
            --如果有index的话排序
            if a.index and b.index==nil then
                return true
            elseif a.index==nil and b.index then
                return false
            end
            if a.index and b.index then
                return a.index > b.index
            else
                if a.level and b.level  then
                    return a.level<b.level
                elseif a.vip and b.vip  then
                    return a.vip<b.vip
                end
            end
            return tonumber(RemoveFirstChar(a.id)) < tonumber(RemoveFirstChar(b.id))
        end

        local photoClone = {}
        for i=1,4 do
            if photoCfg[i] then
                table.insert(photoClone,photoCfg[i])
                table.sort(photoCfg[i],sortFunc)
            end
        end
        return photoClone
    end
    return photoCfg
end

function playerVoApi:getPhotoCfgById(id)
    if id == nil then
        do  return  nil  end
    end
    local classType = string.sub(id,1,1)
    local cfg
    if classType == "p" then--头像
        require "luascript/script/config/gameconfig/playerPhotoCfg"
        self:filterPhoto()
        cfg = playerPhotoCfg[id]
    else
        require "luascript/script/config/gameconfig/playerPhotoOtherCfg"
        if classType == "b" then--头像框
            cfg = playerPhotoOtherCfg.box[id]
        elseif classType == "a" then--挂饰
            cfg = playerPhotoOtherCfg.add[id]
        elseif classType == "e" then--气泡
            cfg = playerPhotoOtherCfg.bubble[id]
            if cfg then
                if cfg.icon == nil then
                    cfg.icon = "playerPhoto_"..id.."l.png"
                elseif cfg.icon ~= "" then
                    local start = string.find(cfg.icon,".png")
                    if start == nil then
                        cfg.icon = cfg.icon.."l.png"
                    end
                end
            end
        end
    end
    if cfg then
        if cfg.icon == nil then
            cfg.icon = "playerPhoto_"..id..".png"
        end
        cfg.id = id--万一配置被传到别的地方时需要用到id呢？还是记录下吧~
    end
    return cfg,classType
end

function playerVoApi:getUnlockStr(id)
    local cfg = self:getPhotoCfgById(id)
    if cfg then
        if cfg.level ~= nil then
            return getlocal("player_photo_unlockByLevel",{cfg.level})
        elseif cfg.vip ~= nil then
            return  getlocal("player_photo_unlockByVip",{cfg.vip})
        elseif cfg.prop ~= nil then
            local item = propCfg[cfg.prop]
            local itemName = ""
            if item ~= nil and item.name ~= nil then
                itemName = getlocal(item.name)
            end
            --
            if item.useGetPic and item.useGetPic.pid then
                local photoId = item.useGetPic.pid
                local pName = playerVoApi:getPhotoNameStr(photoId)
                if pName then
                    itemName = pName
                end
            end
            
            return getlocal("player_photo_unlockByProp",{itemName})
        end
    end
    return getlocal("player_photo_unlockByNull")
end

function playerVoApi:getPhotoNameStr(photoId)
    if playerPhotoCfg[photoId] and playerPhotoCfg[photoId].effect then
        return getlocal("photoName_"..photoId)
    end
end

--是否解锁，只有道具和活动才走这里("p" 头像  "b" 头像框   "a" 挂饰)
function playerVoApi:checkIfActiveById(id)
    if id == nil then
        do return false end
    end
    local lock = false
    local limitTs = self:getPropServerLimitTs(id)
    if limitTs == 0 or (limitTs >0 and base.serverTime < limitTs) then
        lock = true
    end
    return lock
end

--获得使用道具解锁的头像的时间限制信息
function playerVoApi:getPropServerLimitTs(id)
    if id == nil then
        do return 0 end
    end
    local pType = string.sub(id,1,1)
    local limitTs = -1
    if playerVo.piclist2 then
        if playerVo.piclist2[1] and  playerVo.piclist2[1][pType] and type(playerVo.piclist2[1][pType])=="table" then
            for k,v in pairs(playerVo.piclist2[1][pType]) do
                if v and v == id then
                    limitTs = 0
                    return limitTs
                end
            end
        end

        if playerVo.piclist2[2] and  playerVo.piclist2[2][id] then
            limitTs = tonumber(playerVo.piclist2[2][id])
        end
    else--如果还没有加载池子就显示
        limitTs = 0
        -- self:getPlayerPhotoList() -- 2021.1.28 liupengbo优化 放到整合数据内
    end
    return limitTs
end


--头像/头像框/挂饰相关是否已解锁
function playerVoApi:checkIfLockById(id)
    if id == nil then
        do return false end
    end
    
    local cfg,classType = self:getPhotoCfgById(id)
    if cfg and classType then
        if cfg.old ~= nil then 
            do return true end
        elseif cfg.level ~= nil then
            if playerVoApi:getPlayerLevel() >= tonumber(cfg.level) then
                do return true end
            end
        elseif cfg.vip ~= nil then
            if playerVoApi:getVipLevel()  >= tonumber(cfg.vip) then
                do return true end
            end

        elseif cfg.prop ~= nil or cfg.activity ~=nil then
            do 
               return self:checkIfActiveById(id)
            end
        end
    end
    return false
end

--pId 头像 bId 头像框  aId 挂件  uId用户uid，判断是否是gem玩家 defaultBox没有头像框是添加的默认头像框  isGray 是否灰化显示  clickCallBack点击回调
function playerVoApi:getPhotoContainer(pId,bId,aId,uId,defaultBox,isGray,clickCallBack)
    local photoSize = 150
    --加一个统一头像框，头像，头像挂件的容器，不显示，统一缩放
    local function clickContainer()
        if clickCallBack then
            clickCallBack()
        end
    end
    local photoContainer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,6,6),clickContainer)
    photoContainer:setContentSize(CCSizeMake(photoSize,photoSize))
    photoContainer:setOpacity(0)

    --人物头像
    local photoSp=playerVoApi:getPlayerPhotoSpById(pId,nil,isGray)
    photoSp:setAnchorPoint(ccp(0.5,0.5))
    photoSp:setScale(photoSize/math.max(photoSp:getContentSize().width,photoSp:getContentSize().height))
    photoSp:setPosition(getCenterPoint(photoContainer))
    photoContainer:addChild(photoSp,1)
    photoSp:setTag(1)
    
    local boxPic = defaultBox
    if bId then
        local photoCfg = playerVoApi:getPhotoCfgById(bId)
        if photoCfg and photoCfg.icon and photoCfg.icon ~= "" then
            boxPic = photoCfg.icon
        end
    end

    if boxPic then
        local photoBoxSp
        if isGray == true then
            photoBoxSp = GraySprite:createWithSpriteFrameName(boxPic)
        else
            photoBoxSp = CCSprite:createWithSpriteFrameName(boxPic)
        end
        photoBoxSp:setAnchorPoint(ccp(0.5,0.5))
        photoBoxSp:setScale(photoSize/math.max(photoBoxSp:getContentSize().width,photoBoxSp:getContentSize().height))
        photoBoxSp:setPosition(getCenterPoint(photoContainer))
        photoContainer:addChild(photoBoxSp,2)
        photoBoxSp:setTag(2)
    end

    local photoAddPos = ccp(10,photoSize-10)
    local photoAddSp = self:createPhotoAdd(uId,aId)
    if photoAddSp then
        photoAddSp:setAnchorPoint(ccp(0.5,0.5))
        photoAddSp:setPosition(photoAddPos.x, photoAddPos.y)
        photoContainer:addChild(photoAddSp,3)
        photoAddSp:setTag(3)
    end
    return photoContainer
end

--生成头像挂件
function playerVoApi:createPhotoAdd(uId,aId)
    --GM头像
    local photoAddSp
    if uId and GM_UidCfg and GM_UidCfg[uId] == 1 then
        if isGray == true then
            photoAddSp = GraySprite:createWithSpriteFrameName("playerPhoto_gm.png")
        else
            photoAddSp = CCSprite:createWithSpriteFrameName("playerPhoto_gm.png")
        end
    elseif aId then
        local addCfg = playerVoApi:getPhotoCfgById(aId)
        if addCfg and addCfg.icon and addCfg.icon ~= "" then
            if addCfg.aT then
                if type(addCfg.aT) == "table" then
                    local pzFrameName=addCfg.icon..addCfg.aT[1]..".png"
                    if isGray == true then
                        photoAddSp=GraySprite:createWithSpriteFrameName(pzFrameName)
                    else
                        photoAddSp=CCSprite:createWithSpriteFrameName(pzFrameName)
                    end
                    if isGray ~= true then
                        local pzArr=CCArray:create()
                        for kk=addCfg.aT[1],addCfg.aT[2] do
                            local nameStr=addCfg.icon..kk..".png"
                            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                            if frame then
                                pzArr:addObject(frame)
                            end
                        end
                        local animation=CCAnimation:createWithSpriteFrames(pzArr)
                        animation:setDelayPerUnit(0.1)
                        local animate=CCAnimate:create(animation)
                        local dTime = 5 - math.ceil((deviceHelper:getRandom()/100)*3)
                        if dTime < 0 then
                            dTime = 2
                        end
                        local delayTime = CCDelayTime:create(dTime)
                        local seq=CCSequence:createWithTwoActions(delayTime,animate)
                        local repeatForever=CCRepeatForever:create(seq)
                        photoAddSp:runAction(repeatForever)
                    end
                elseif type(addCfg.aT) == "number" then
                    if addCfg.aT == 1 then
                        specialFlag = 1
                        if isGray == true then
                            photoAddSp = GraySprite:createWithSpriteFrameName(addCfg.icon)
                        else
                            photoAddSp = CCSprite:createWithSpriteFrameName(addCfg.icon)
                        end

                        local addSp2
                        if isGray == true then
                            addSp2 = GraySprite:createWithSpriteFrameName(addCfg.icon)
                        else
                            addSp2 = CCSprite:createWithSpriteFrameName(addCfg.icon)
                        end
                        addSp2:setAnchorPoint(ccp(0.5,0.5))
                        addSp2:setPosition(photoSize-photoAddPos.x*2 + photoAddSp:getContentSize().width*0.5,photoAddSp:getContentSize().height*0.5)
                        photoAddSp:addChild(addSp2)
                        addSp2:setFlipX(true)
                    end
                end
            else
                if isGray == true then
                    photoAddSp = GraySprite:createWithSpriteFrameName(addCfg.icon)
                else
                    photoAddSp = CCSprite:createWithSpriteFrameName(addCfg.icon)
                end
            end
        end
    end
    return photoAddSp
end

--otherIdTb {头像框id，挂饰id},pSize头像尺寸 posTb {头像框坐标，挂饰坐标}  pOrder 层级关系,bgSp 父容器  
-- defaultBox 默认的头像框图片
--posTb 必传
function playerVoApi:createPhotoOthers(otherIdTb,posTb,pSize,pOrder,bgSp,defaultBox,uid,showGm,isGray)
    local photoBoxSp,photoAddSp
    local photoBoxPos,photoAddPos
    if pSize == nil then
        pSize = 150
    end
    local photoBox,photoAdd
    if otherIdTb and type(otherIdTb) == "table" then
        if otherIdTb[1] and otherIdTb[1] ~= "" then
            photoBox = tostring(otherIdTb[1])
        end
        if otherIdTb[2] and otherIdTb[2] ~= "" then
            photoAdd = tostring(otherIdTb[2])
        end
    end

    if posTb and type(posTb) == "table" then
        photoBoxPos = posTb[1]
        photoAddPos = posTb[2]
    end

    local boxPic = defaultBox
    if photoBox and photoBoxPos then
        local photoCfg = playerVoApi:getPhotoCfgById(photoBox)
        if photoCfg and photoCfg.icon and photoCfg.icon ~= "" then
            boxPic = photoCfg.icon
        end
    end

    if boxPic then
        if isGray == true then
            photoBoxSp = GraySprite:createWithSpriteFrameName(boxPic)
        else
            photoBoxSp = CCSprite:createWithSpriteFrameName(boxPic)
        end
        photoBoxSp:setAnchorPoint(ccp(0.5,0.5))
        photoBoxSp:setScale(pSize/photoBoxSp:getContentSize().width)
        photoBoxSp:setPosition(photoBoxPos.x, photoBoxPos.y)
        bgSp:addChild(photoBoxSp,pOrder)
    end

    if showGm == nil then
        showGm = true
    end

    --GM头像
    if uid and GM_UidCfg and GM_UidCfg[uid] == 1 and photoAddPos and showGm == true then
        photoAddPos = ccp(photoAddPos.x + 10, photoAddPos.y - 7)
        if isGray == true then
            photoAddSp = GraySprite:createWithSpriteFrameName("playerPhoto_gm.png")
        else
            photoAddSp = CCSprite:createWithSpriteFrameName("playerPhoto_gm.png")
        end
        photoAddSp:setAnchorPoint(ccp(0.5,0.5))
        photoAddSp:setScale((pSize+10)/150)
        photoAddSp:setPosition(photoAddPos.x, photoAddPos.y)
        bgSp:addChild(photoAddSp,pOrder+1)
    elseif photoAdd and photoAddPos then
        local addCfg = playerVoApi:getPhotoCfgById(photoAdd)
        if addCfg and addCfg.icon and addCfg.icon ~= "" then
            if addCfg.aT and type(addCfg.aT) == "table" then
                photoAddPos = ccp(photoAddPos.x + 7, photoAddPos.y - 7)
                local pzFrameName=addCfg.icon..addCfg.aT[1]..".png"
                if isGray == true then
                    photoAddSp=GraySprite:createWithSpriteFrameName(pzFrameName)
                else
                    photoAddSp=CCSprite:createWithSpriteFrameName(pzFrameName)
                end
                photoAddSp:setAnchorPoint(ccp(0.5,0.5))
                photoAddSp:setScale((pSize+7)/150)
                photoAddSp:setPosition(photoAddPos.x, photoAddPos.y)
                bgSp:addChild(photoAddSp,pOrder+1)
                
                if isGray ~= true then
                    local pzArr=CCArray:create()
                    for kk=addCfg.aT[1],addCfg.aT[2] do
                        local nameStr=addCfg.icon..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        if frame then
                            pzArr:addObject(frame)
                        end
                    end
                    local animation=CCAnimation:createWithSpriteFrames(pzArr)
                    animation:setDelayPerUnit(0.1)
                    local animate=CCAnimate:create(animation)
                    local dTime = 5 - math.ceil((deviceHelper:getRandom()/100)*3)
                    if dTime < 0 then
                        dTime = 2
                    end
                    local delayTime = CCDelayTime:create(dTime)
                    local seq=CCSequence:createWithTwoActions(delayTime,animate)
                    local repeatForever=CCRepeatForever:create(seq)
                    photoAddSp:runAction(repeatForever)
                end
            else
                local specialFlag = 0
                if addCfg.aT and type(addCfg.aT) == "number" then
                    if addCfg.aT == 1 then
                        specialFlag = 1
                        if isGray == true then
                            photoAddSp = GraySprite:createWithSpriteFrameName(addCfg.icon)
                        else
                            photoAddSp = CCSprite:createWithSpriteFrameName(addCfg.icon)
                        end
                        local addX,addY = 11,8
                        if bgSp:getContentSize().height < 100 then
                            addX = 8
                            addY = 15
                        end
                        photoAddSp:setAnchorPoint(ccp(1,0.5))
                        photoAddSp:setScale((pSize+7)/150)
                        photoAddSp:setPosition(photoAddPos.x+addX,photoAddPos.y+addY)
                        bgSp:addChild(photoAddSp,pOrder+1)
                        local addSp2
                        if isGray == true then
                            addSp2 = GraySprite:createWithSpriteFrameName(addCfg.icon)
                        else
                            addSp2 = CCSprite:createWithSpriteFrameName(addCfg.icon)
                        end
                        addSp2:setAnchorPoint(ccp(1,0.5))
                        addSp2:setPosition(photoAddSp:getContentSize().width + bgSp:getContentSize().width-photoAddSp:getPositionX()*2+addSp2:getContentSize().width,photoAddSp:getContentSize().height*0.5)--photoAddSp:getContentSize().width*0.5+pSize-7
                        photoAddSp:addChild(addSp2)
                        addSp2:setFlipX(true)
                    end
                end 
                if specialFlag == 0 then
                    photoAddPos = ccp(photoAddPos.x + 7, photoAddPos.y - 7)
                    if isGray == true then
                        photoAddSp = GraySprite:createWithSpriteFrameName(addCfg.icon)
                    else
                        photoAddSp = CCSprite:createWithSpriteFrameName(addCfg.icon)
                    end
                    photoAddSp:setAnchorPoint(ccp(0.5,0.5))
                    photoAddSp:setScale((pSize+7)/150)
                    photoAddSp:setPosition(photoAddPos.x, photoAddPos.y)
                    bgSp:addChild(photoAddSp,pOrder+1)
                end
            end
        end
    end
    return photoBoxSp,photoAddSp
end


--得到一组头像sp（背景框->头像->头像框->挂件）
--id 头像,pic2 头像框和挂件集合,bgName背景框,clickCallBack 点击头像的返回事件
--theUid 所显示头像信息的玩家UID
function playerVoApi:getPlayerPhotoSpGroup(pic1,pic2,bgName,clickCallBack,theUid,defaultBox,isGray)
    local photoSp=playerVoApi:getPlayerPhotoSpById(pic1,clickCallBack,isGray)
    local isHideBg = false
    if bgName == nil then
        isHideBg = true
        bgName = "Icon_BG.png"
    end
    local playerPic 
    if clickCallBack ~= nil then
        playerPic = LuaCCSprite:createWithSpriteFrameName(bgName,clickCallBack)
    elseif isGray == true then
        playerPic = GraySprite:createWithSpriteFrameName(bgName)
    else
        playerPic = CCSprite:createWithSpriteFrameName(bgName)
    end
    local picSize = playerPic:getContentSize().width
    photoSp:setScale((picSize - 10)/photoSp:getContentSize().width)
    photoSp:setPosition(getCenterPoint(playerPic))
    playerPic:addChild(photoSp,1)
    if isHideBg == true then
        playerPic:setOpacity(0)
    end

    local posTb = {
        getCenterPoint(playerPic),
        ccp(0,playerPic:getContentSize().height-5)
    }
    local photoBoxSp,photoAddSp = playerVoApi:createPhotoOthers(pic2,posTb,playerPic:getContentSize().width,2,playerPic,defaultBox,theUid,nil,isGray)
    return playerPic,photoSp,photoBoxSp,photoAddSp
end


--得到一组头像sp（背景框->头像->头像框->挂件）
--id 头像,pic2 头像框和挂件集合,bgName背景框,clickCallBack 点击头像的返回事件
--theUid 所显示头像信息的玩家UID
function playerVoApi:getPlayerPhotoSpGroup2(pic1,pic2,bgName,clickCallBack,theUid,defaultBox,isGray,isHideBgWhenHadBox)
    local isHideBg = false
    if bgName == nil then
        isHideBg = true
        bgName = "Icon_BG.png"
    end
    local playerPic 
    if clickCallBack ~= nil then
        playerPic = LuaCCSprite:createWithSpriteFrameName(bgName,clickCallBack)
    elseif isGray == true then
        playerPic = GraySprite:createWithSpriteFrameName(bgName)
    else
        playerPic = CCSprite:createWithSpriteFrameName(bgName)
    end
    
    local bPic,aPic
    if pic2 then
        bPic = pic2[1]
        aPic = pic2[2]
    end
    local photoContainer = self:getPhotoContainer(pic1,bPic,aPic,theUid,defaultBox,isGray,nil)
    photoContainer:setAnchorPoint(ccp(0.5,0.5))
    photoContainer:setPosition(getCenterPoint(playerPic))
    playerPic:addChild(photoContainer)

    --注意：这里容器的大小一定要跟背景框的大小一致，因为有时候若有头像框会隐藏背景，这样当有多个头像显示时就要求有头像框和没有头像框的尺寸保持一致
    photoContainer:setScale(playerPic:getContentSize().width/photoContainer:getContentSize().width)

    if isHideBg == true then
        playerPic:setOpacity(0)
    end

    if isHideBg == false and isHideBgWhenHadBox == true then
        if tolua.cast(photoContainer:getChildByTag(2),"CCSprite") then
            playerPic:setOpacity(0)
        elseif playerPic:getContentSize().width < photoContainer:getContentSize().width then
            local photoSp = tolua.cast(photoContainer:getChildByTag(1),"CCSprite")
            if photoSp then
                photoSp:setScale((photoContainer:getContentSize().width-20)/math.max(photoSp:getContentSize().width,photoSp:getContentSize().height))
            end
        end
    end

    return playerPic,photoContainer
end


--永久性"picstore":{"e":{},"p":{},"a":{}}，有实效性"picstore2":{},
function playerVoApi:resetPicList(picstore,picstore2)
    playerVo:resetPicList(picstore,picstore2)
end

function playerVoApi:getPlayerPhotoList(callback)
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data and (sData.data.picstore or sData.data.picstore2) then
                self:resetPicList(sData.data.picstore,sData.data.picstore2)
                if callback then
                    callback()
                end
            end
        end
    end
    socketHelper:getPlayerPhoto(onRequestEnd)
end

--头像池是否已经初始化成功
function playerVoApi:picListIsInit()
    if playerVo.piclist2 then
        return true
    end
    return false
end

--判断是否可以使用头像类相关道具(有时间限制，未初始化头像池之前不能使用)
function playerVoApi:checkIfCanUsePhotoProp(useGetPic)
    if useGetPic then
        if useGetPic.durationTime == nil  then
            return 1
        elseif useGetPic.durationTime > 0 then
            local pid = useGetPic.pid
            if pid then
                if playerVo.piclist2 and playerVo.piclist2[2] and SizeOfTable(playerVo.piclist2[2]) > 0 then
                    local pType = string.sub(pid,1,1)
                    local hadNum = 0
                    for k,v in pairs(playerVo.piclist2[2]) do
                        if k and string.sub(k,1,1) == pType then
                            if v > 0 and base.serverTime < v then
                                if k == pid then
                                    return 3
                                end
                                hadNum = hadNum + 1
                            end
                        end
                    end
                    if hadNum < 2 then
                        return 1
                    else
                        return 2
                    end
                end
            end
        end
    end
    return nil--不符合判定条件(传值错误或头像池未初始化)
end

function playerVoApi:GetPlayerBgIcon(icon,callback,iconBackSp,iconSize,bgSize)
    local iconSp
    if type(icon) == "string" then
        iconSp = CCSprite:createWithSpriteFrameName(icon)
    else
        iconSp = icon   
    end
    if iconSp==nil then
        iconSp=CCSprite:create(icon)
        iconSp:setScale(70/150)
    end
    local bgScale = 1
    if iconBackSp~=nil then
        local iconBg
        if callback~=nil then
            iconBg=LuaCCSprite:createWithSpriteFrameName(iconBackSp,callback)
        else
            iconBg=CCSprite:createWithSpriteFrameName(iconBackSp)
        end
        iconSp:setPosition(getCenterPoint(iconBg))
        iconBg:addChild(iconSp)
        if bgSize then
            bgScale = bgSize/iconBg:getContentSize().width
            iconBg:setScale(bgScale)
        else
            iconBg:setScale(1)
        end
        if iconSize then
            iconSp:setScale(iconSize/(iconSp:getContentSize().width*bgScale))
        end
        return iconBg
    else
        local iconBg
        if callback~=nil then
            iconBg=LuaCCSprite:createWithSpriteFrameName("Icon_BG.png",callback)
        else
            iconBg=CCSprite:createWithSpriteFrameName("Icon_BG.png")
        end
        iconSp:setPosition(getCenterPoint(iconBg))
        iconBg:addChild(iconSp)
        if bgSize then
            bgScale = bgSize/iconBg:getContentSize().width
            iconBg:setScale(bgScale)
        else
            iconBg:setScale(1)
        end
        if iconSize then
            iconSp:setScale(iconSize/(iconSp:getContentSize().width*bgScale))
        end
        return iconBg
    end
    
end

-- 集结队列 设置队长的坐标
function playerVoApi:setCaptainStartPoint(point)
    playerVo.startCaptainPosition = point
end

-- 集结队列 获取队长的坐标
function playerVoApi:getCaptainStartPoint()
    return playerVo.startCaptainPosition
end

function playerVoApi:setStartPoint(point)
    playerVo.startPosition = point
end

function playerVoApi:getStartPoint()
    return playerVo.startPosition
end

--得到锁定战报所需要的最小vip等级
function playerVoApi:getLockReportVip()
    local vipRelatedCfg=playerCfg.vipRelatedCfg or {}
    local lockReportNum=vipRelatedCfg.lockmailNum or {}
    for k,v in pairs(lockReportNum) do
        if v and v > 0 then
            return (k-1)
        end
    end
    return nil
end

function playerVoApi:getMaxLockReportNum()
    local vipRelatedCfg=playerCfg.vipRelatedCfg or {}
    local lockReportNum=vipRelatedCfg.lockmailNum or {}
    local vip = self:getVipLevel()
    return lockReportNum[vip+1] or 0
end

function playerVoApi:addLockReportNum()
    local maxNum = self:getMaxLockReportNum()
    if playerVo.lockReportNum < maxNum then
        playerVo.lockReportNum = playerVo.lockReportNum + 1
    end
end

function playerVoApi:reduceLockReportNum()
    if playerVo.lockReportNum > 0 then
        playerVo.lockReportNum = playerVo.lockReportNum - 1
    end
end

function playerVoApi:getLockReportNum()
    return playerVo.lockReportNum
end

--在线时长
function playerVoApi:getOlt()
    return playerVo.olt
end

function playerVoApi:getTitle()
return playerVo.title
end

function playerVoApi:setTitle(title)
playerVo.title=title
end

function playerVoApi:getSkinVo()
    if base.baseSkinSwitch2 == 1 then
        local skinId,etTs = baseSkinVoApi:getUseSkinId()
        if skinId and etTs then
            local skinVo = {}
            skinVo.id = skinId or 0
            skinVo.et = etTs or 0
            return skinVo
        end
    end
    return playerVo.skinVo
end

function playerVoApi:getWallVo()
    if base.baseWallSwitch == 1 then
        local wallId,etTs = baseWallVoApi:getUseWallId()
        if wallId and etTs then
            local wallVo = {}
            wallVo.id = wallId or 0
            wallVo.et = etTs or 0
            return wallVo
        end
    end
    return playerVo.wallVo
end

function playerVoApi:getSwichOfGXH()
    if base.gxh==0 then
        return false
    end
    return true
end

function playerVoApi:getMaxWorldLv()
    return math.min(self:getMaxLvByKey("roleMaxLevel")-20,SizeOfTable(goldMineCfg.worldExp))
end


function playerVoApi:setWorldLv(lv)
    if tonumber(lv)<=tonumber(self.worldLv) then
        do return end
    end
    local maxLv=self:getMaxWorldLv()
    if lv>=tonumber(maxLv) then
        lv=tonumber(maxLv)
    end
    self.worldLv=lv
end

function playerVoApi:getWorldLv()
    return self.worldLv
end

function playerVoApi:setCurWorldExp(exp)
    if exp==nil then
        exp=0
    end
    if tonumber(exp)<=tonumber(self.curWorldExp) then
        do return end
    end
    local maxLv=self:getMaxWorldLv()
    if tonumber(exp)>tonumber(goldMineCfg.worldExp[maxLv]) then
        exp=goldMineCfg.worldExp[maxLv]
    end
    self.curWorldExp=tonumber(exp)
end

function playerVoApi:getCurWorldExp()
    return self.curWorldExp
end

function playerVoApi:getNeedWorldExp()
    local lastExp=0
    local totalExp=0
    local need=0
    if goldMineCfg.worldExp then
        if goldMineCfg.worldExp[self.worldLv+1] then
            totalExp=goldMineCfg.worldExp[self.worldLv+1]
        end
        if goldMineCfg.worldExp[self.worldLv] then
            lastExp=goldMineCfg.worldExp[self.worldLv]
        end
    end
    if tonumber(totalExp-lastExp)>0 then
        need=tonumber(totalExp-lastExp)
    end
    return need
end

function playerVoApi:getWorldExpPercent()
    local needExp=0
    local curExp=0
    local lastExp=0
    local nextExp=0
    if goldMineCfg.worldExp[self.worldLv] then
        lastExp=goldMineCfg.worldExp[self.worldLv]
    end
    if goldMineCfg.worldExp[self.worldLv+1] then
        nextExp=goldMineCfg.worldExp[self.worldLv+1]
    end
    needExp=tonumber(nextExp-lastExp)
    curExp=tonumber(self.curWorldExp-lastExp)
    if nextExp<=0 then
        needExp=0
    end
    if curExp<=0 then
        curExp=0
    end
    if needExp==0 then
        return 0
    else
        local percent=curExp/needExp*100
        percent=string.format("%4.2f",percent)
        return percent
    end
end

function playerVoApi:isWorldLvTop()
    local isTop=false
    local maxLv=self:getMaxWorldLv()
    if self.worldLv>=tonumber(maxLv) then
        isTop=true
    end
    return isTop
end

--得到vip免费加速的时间
function playerVoApi:getFreeTime(temVip)
    local vip
    if temVip==nil then
        vip = playerVo.vip+1
    else
        vip = temVip+1
    end
     
    local time = 0
    local freespeedtimeTb = playerCfg.freespeedtime or {}
    time =  freespeedtimeTb[vip] or freespeedtimeTb[#freespeedtimeTb] or 0
    return time
end

-- 是否可以免费加速
function playerVoApi:checkCanSpeedFree(leftTime)
    if base.fs~=1 then
        return false
    end
    local time = self:getFreeTime()
    if leftTime<=time then
        return true
    else
        return false
    end
end


function playerVoApi:setPlayerAge(age)
    self.age = age
end

function playerVoApi:getPlayerAge()
    if self.age then
        return self.age
    end
    return nil
end

--返回发送聊天信息时附带的玩家信息
function playerVoApi:getPlayerDataForChatMsg(sType,cType,msg)
    local allianceName
    local allianceRole
    local allianceVo=allianceVoApi:getSelfAlliance()
    if allianceVo then
        allianceName=allianceVo.name
        allianceRole=allianceVo.role
    end
    local params = {
        subType=sType,
        contentType=cType,
        message=msg,
        level=self:getPlayerLevel(),
        rank=self:getRank(),
        power=self:getPlayerPower(),
        uid=self:getUid(),
        name=self:getPlayerName(),
        pic=self:getPic(),
        pic2=self:getPicOther(),
        ts=base.serverTime,
        allianceName=allianceName,
        allianceRole=allianceRole,
        vip=self:getVipLevel(),
        language=G_getCurChoseLanguage(),
        wr=self:getServerWarRank(),
        st=self:getServerWarRankStartTime(),
        title=self:getTitle()
    }
    return params
end

--群雄争霸携带资金，提取资金用
function playerVoApi:getServerWarLocalUsegems()
    if playerVo and playerVo.funds then
        return playerVo.funds or 0
    end
    return 0
end
function playerVoApi:setServerWarLocalUsegems(funds)
    playerVo.funds=funds
end
--馈赠红包相关 start
function playerVoApi:getRedGiftTb(channel,needSort)
    if channel and self.redGiftTb and self.redGiftTb[channel]  then
        if needSort then
            local function sortFunc(a,b)
                if a.id and b.id then
                    local aTs = tonumber(Split(a.id,"_")[1])
                    local bTs = tonumber(Split(b.id,"_")[1])
                    return aTs<bTs
                end
                return false
            end
            table.sort(self.redGiftTb[channel],sortFunc)
        end
        return self.redGiftTb[channel]
    end
    return nil
end

function playerVoApi:getRedGiftInitFlag(channel)
    if channel and self.redGiftInitFlagTb then
        return self.redGiftInitFlagTb[channel]
    end
    return 0
end

function playerVoApi:getAllRedGiftTb()
    if self.redGiftTb then
        local tb = self:getRedGiftTb(1)
        local allianceTb = self:getRedGiftTb(2)
        for k,v in pairs(allianceTb) do
            if v and v.id then
                table.insert(tb,v)
            end
        end
        -- local function sortFunc(a,b)
        --     if a.id and b.id then
        --         local aTs = tonumber(Split(a.id,"_")[1])
        --         local bTs = tonumber(Split(b.id,"_")[1])
        --         return aTs<bTs
        --     end
        --     return false
        -- end
        -- table.sort(tb,sortFunc)
        return tb
    end
    return nil
end

function playerVoApi:updateRedGiftTb(redGiftInfo)
    if redGiftInfo then
        local tb = self:getRedGiftTb(redGiftInfo.channel)
        local hadFlag = false
        if tb ~= nil then
            for k,v in pairs(tb) do
                if v.id == redGiftInfo.id then
                    v.list = redGiftInfo.list
                    v.status = redGiftInfo.status--status=2是领取完的
                    v.received = redGiftInfo.received--received=1是玩家领取过
                    hadFlag = true
                end
            end
        end
        if hadFlag == false then
            if self.redGiftTb == nil then
                self.redGiftTb = {{},{}}
            end
            if self.redGiftTb[redGiftInfo.channel] then
                table.insert(self.redGiftTb[redGiftInfo.channel],redGiftInfo)
                if SizeOfTable(self.redGiftTb[redGiftInfo.channel]) > 30 then
                    table.remove(self.redGiftTb[redGiftInfo.channel],1)
                end
                -- local function sortFunc(a,b)
                --     if a.id and b.id then
                --         local aTs = tonumber(Split(a.id,"_")[1])
                --         local bTs = tonumber(Split(b.id,"_")[1])
                --         return aTs<bTs
                --     end
                --     return false
                -- end
                -- table.sort(self.redGiftTb[redGiftInfo.channel],sortFunc)
            end
        end
    end
end


function playerVoApi:getRedGiftInfoFromTb(redid,channel)
    local tb
    if channel then
        tb = self:getRedGiftTb(channel)
    else
        tb = self:getAllRedGiftTb()
    end
    if tb ~= nil then
        for k,v in pairs(tb) do
            if v.id == redid then
                return v
            end
        end
    end
    return nil
end

function playerVoApi:getRedInformation(redid,callback)
    if redid then
        local function getRedInfo(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then            
                if sData and sData.data then
                    local redGiftInfo = sData.data.rb--该红包的详细信息
                    if redGiftInfo then
                        playerVoApi:updateRedGiftTb(redGiftInfo)
                    end
                    local flag = sData.data.flag
                    local flagTip
                    if flag == 3 then -- 红包不存在
                        flagTip = getlocal("redBag_notExist")
                    elseif flag == 4 then -- 红包派发完了
                        flagTip = getlocal("activity_grabRed_grabOver")
                    elseif redGiftInfo and redGiftInfo.uid ~= self:getUid() then --当前玩家自己发出的红包
                        if flag == 1 then -- 红包抢夺成功
                            flagTip = getlocal("activity_grabRed_grabSuccess")
                            if sData.data.addgems then
                                local getGems = sData.data.addgems
                                G_showRewardTip(FormatItem({u={{gems=getGems,index=1}}}))
                                playerVoApi:setValue("gems",playerVoApi:getGems()+getGems)
                            end
                            if base.commonDialogOpened_WeakTb["chatDialog"]~=nil then
                                base.commonDialogOpened_WeakTb["chatDialog"]:refreshJustTv()
                            end
                        elseif flag == 2 then --已经领取过
                            flagTip = getlocal("activity_grabRed_grabed")
                        end
                    end
                    if flagTip then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),flagTip,30)
                    end

                    if redGiftInfo and redGiftInfo.id and callback then
                        callback(redGiftInfo)
                    end                    
                end
            end
        end
        socketHelper:getRedGiftInformation(redid,getRedInfo)
    end
end


function playerVoApi:getRedGiftsByChannel(channel,callback)
    local function getRedGiftFun(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then            
            if sData and sData.data then
                if self.redGiftTb == nil then
                    self.redGiftTb = {{},{}}
                end

                if self.redGiftInitFlagTb == nil then
                    self.redGiftInitFlagTb = {0,0}
                end
                if sData.data.wordrb then
                    self.redGiftTb[1] = sData.data.wordrb
                    self.redGiftInitFlagTb[1] = 1
                    -- local function sortFunc(a,b)
                    --     if a.id and b.id then
                    --         local aTs = tonumber(Split(a.id,"_")[1])
                    --         local bTs = tonumber(Split(b.id,"_")[1])
                    --         return aTs<bTs
                    --     end
                    --     return false
                    -- end
                    -- table.sort(self.redGiftTb[1],sortFunc)
                end

                if sData.data.alliancerb then
                    self.redGiftTb[2] = sData.data.alliancerb
                    self.redGiftInitFlagTb[2] = 1
                    -- local function sortFunc(a,b)
                    --     if a.id and b.id then
                    --         local aTs = tonumber(Split(a.id,"_")[1])
                    --         local bTs = tonumber(Split(b.id,"_")[1])
                    --         return aTs<bTs
                    --     end
                    --     return false
                    -- end
                    -- table.sort(self.redGiftTb[2],sortFunc)
                end
                if callback then
                    callback()
                end                    
            end
        end
    end
    socketHelper:getRedGiftsByChannel(channel,getRedGiftFun)
end


--馈赠红包相关 end


--获取使用改名卡修改玩家名字剩余的CD时间
function playerVoApi:getChangeNameCD()
    if playerVo and playerVo.nameChangedCD then
        local cfgCd = propCfg["p3308"].useCDTime
        if base.serverTime >= playerVo.nameChangedCD + cfgCd then
            return 0
        end
        return playerVo.nameChangedCD + cfgCd - base.serverTime
    end
    return 0
end

function playerVoApi:setChangeNameCD()
    if playerVo then
        playerVo.nameChangedCD = base.serverTime
    end
end


function playerVoApi:setWorldCupTimes(num)
    self.worldCupTimes = num
    self.worldCupTs = base.serverTime
end

function playerVoApi:getWorldCupTimes()
    if self.worldCupTimes then
        return self.worldCupTimes,self.worldCupTs
    end
    return 0
end

-- 设置lastLevel
function  playerVoApi:setPlayerLastLevel(uid,level)
    local key=self:getPlayerLastKey(uid)
    CCUserDefault:sharedUserDefault():setIntegerForKey(key,level)
    CCUserDefault:sharedUserDefault():flush()
    self.playerLastLevel=level
end

function  playerVoApi:getPlayerLastKey(uid)
    local lastLevelKey="playerLastLevel@"..tostring(uid).."@"..tostring(base.curZoneID)
    return lastLevelKey
end

--玩家等级发生变化的处理
function playerVoApi:onPlayerLvChanged(lastLevel)
    --成绩系统首次解锁的时候拉取一下成就系统数据
    if achievementVoApi then
        achievementVoApi:onPlayerLvChanged(lastLevel)
    end
    if medalVoApi and medalVoApi:isOpenMedal() == 1 and otherGuideMgr:checkGuide(96) ==false then
        eventDispatcher:dispatchEvent("guid.medal")
    end
end

function playerVoApi:showPlayerDialog(tabType,layerNum,isGuide,isShowPhoto)
    require "luascript/script/game/scene/gamedialog/playerDialog/playerDialog"
    local td=playerDialog:new(tabType,layerNum,isGuide,isShowPhoto)
    local tbArr={getlocal("playerInfo"),getlocal("skillTab"),getlocal("buildingTab")}
    if armyUniformVoApi:checkOpen()==true then -- 军装页签
        table.insert(tbArr,getlocal("armyUniform_title"))
        td.titleSize = 20
    end
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("playerRole"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
    td:tabClick(tabType-1)
    return td
end

-- function playerVoApi:showHoner(tabType,layerNum,isGuide)
--     self:showPlayerDialog(tabType,layerNum,isGuide)
--     local lv,cur,nextV = playerVoApi:getHonorInfo()
--     if lv>=playerVoApi:getMaxLvByKey("roleMaxLevel") or G_isToday(base.userInfoDaily_honors) then
--         do return end
--     end
--     require "luascript/script/game/scene/gamedialog/prestigeDialog"
--     local td=prestigeDialog:new(self.layerNum+1)
--     local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("reputation_scene_title"),true,self.layerNum+1)
--     sceneGame:addChild(dialog,self.layerNum+1)
--     PlayEffect(audioCfg.mouseClick)
-- end

function playerVoApi:setPlayerTotalTroopNum(num)
    self.playerTotalTroopNum = tonumber(num) or 0
end

-- 获取小助手开启等级
function playerVoApi:getLittleHelperOpenLv()
    return playerCfg.littleHelperOpenLv
end

function playerVoApi:setRebindStatus(status)
    self.usRebindStatus = status
    print("playerVoApi:setRebindStatus = ",status)
end

function playerVoApi:checkUsAccountIsRebind()
    if self.usRebindStatus == "bind" then
        return true
    else
        return false
    end
end

function playerVoApi:getSuccessNum(level)
    -- vip加成
    local commandedSpeed=playerCfg.commandedSpeed[playerVoApi:getVipLevel()+1]
    -- 内政官buff加成
    local buffNum=G_addBuff("b54") or 0
    local addTotal = commandedSpeed + buffNum
    print("getSuccessNum == ",commandedSpeed,buffNum,addTotal)
    local str4 = getlocal("tip_succeedRate",{playerVoApi:getTroopsSuccessByLv(level)})
    if addTotal>0 and playerVoApi:getTroops()<playerVoApi:getMaxLvByKey("roleMaxLevel") then
        local commandedSpeedStr=addTotal*playerVoApi:getTroopsSuccessByLv(level)
        str4 = getlocal("tip_succeedRate",{playerVoApi:getTroopsSuccessByLv(level)}).."+"..commandedSpeedStr.."%"
    end
    
    --提高统率概率的活动 "data":{"attackIsland":{"propRate":0.3,"exp":0.2},"troopsup":{"upRate":0.1},"attackChallenge":{"exp":0.2}}
    local luckupActive=activityVoApi:getActivityVo("luckUp")
    if luckupActive and playerVoApi:getTroops()<playerVoApi:getMaxLvByKey("roleMaxLevel") then
        if luckupActive.otherData and luckupActive.st and luckupActive.et and base.serverTime>luckupActive.st and base.serverTime<luckupActive.et  then
            if luckupActive.otherData.troopsup and luckupActive.otherData.troopsup.upRate then
                local upRate=tonumber(luckupActive.otherData.troopsup.upRate)
                local sPersent=playerVoApi:getTroopsSuccessByLv(level)
                str4 = str4.."+"..sPersent*upRate.."%"
            end
        end
    end
    return str4
end

-- 获取当前vip等级对应的所有舰队属性加成(排除带兵量和先手值)
-- vip14及以上才会有，所以14以下不处理
function playerVoApi:getVipAddAttrForFleet()
    local lv = self:getVipLevel()
    local attTb = {}
    local minLv = 14
    if lv < minLv then
        return attTb
    end
    local cfgLv = lv + 1
    for attKey, cfg in pairs(playerCfg.vipAttr) do
        if cfg[cfgLv] > 0 and attKey ~= "add" and attKey ~= "first" then
            if attTb[attKey] == nil then
                attTb[attKey] = 0
            end
            attTb[attKey] = attTb[attKey] + cfg[cfgLv]
        end
    end
    return attTb
end

-- 获取vip对带兵量的加成数量
function playerVoApi:getVipAddTroopNum()
    local lv = self:getVipLevel()
    local num = 0
    local minLv = 14
    if lv < minLv then
        return num
    end
    local cfgLv = lv + 1
    local cfg = playerCfg.vipAttr.add
    if cfg[cfgLv] then
        num = cfg[cfgLv]
    end
    return num
end

function playerVoApi:getResByrkey(rkey, securityf)
    if rkey == "r1" then
        return self:getR1(securityf)
    elseif rkey == "r2" then
        return self:getR2(securityf)
    elseif rkey == "r3" then
        return self:getR3(securityf)
    elseif rkey == "r4" then
        return self:getR4(securityf)
    elseif rkey == "r5" or rkey == "gold" then
        return self:getGold(securityf)
    else
        return playerVo[rkey] or 0
    end
    return 0
end

function playerVoApi:useResNum(rkey, costNum)
    if rkey == "r1" then
        return self:useResource(costNum,0,0,0,0,0)
    elseif rkey == "r2" then
        return self:useResource(0, costNum,0,0,0,0)
    elseif rkey == "r3" then
        return self:useResource(0, 0, costNum,0,0,0)
    elseif rkey == "r4" then
        return self:useResource(0, 0, 0, costNum,0,0)
    elseif rkey == "r5" or rkey == "gold" then
        return self:useResource(0, 0, 0, 0, costNum,0)
    elseif rkey == "gems" then
        return self:useResource(0, 0, 0, 0, 0, costNum)
    end
end

-- 叛军天眼buff同步数据
function playerVoApi:setRebelBuffEndTs(mt)
    playerVo.flags.mt = mt
end

-- 叛军天眼buff是否生效
function playerVoApi:isRebelBuffActive()
    local mt = playerVo.flags.mt or 0
    if base.serverTime >= mt then
        return false, mt
    else
        return true, mt
    end
end

------------------------------ 名片 ------------------------------

-- 名片开关 todo
function playerVoApi:checkCardOpen(showTips)
    do return true end
    if G_checkSwitchOpen("cardSwitch") == false then
        if showTips == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage180"), 28)
        end
        return false
    end
    return true
end

-- 当前使用的名片
function playerVoApi:getUsingCard()
    local id
    if playerVo.pic2 and playerVo.pic2[4] and playerVo.pic2[4] ~= "" then
        id = playerVo.pic2[4]
    end
    if id then
        local cardCd = playerVoApi:getCardStatus(id)
        if cardCd and (cardCd==0 or (cardCd > 0 and base.serverTime < cardCd)) then
            return id, cardCd
        end
    end
end

-- 名片配置
function playerVoApi:getBusinessCardCfg(cid)
    local cardList = vipVoApi:getSVIPCfg("businessCard")
    if cid then
        return cardList[cid]
    else
        return cardList
    end
end

-- 名片展示排序
function playerVoApi:filterCardList()
    local ret = {}
    local allCard = self:getBusinessCardCfg()
    for k, v in pairs(allCard) do
        if v.isShow == 1 then
            if v.areaShow == 0 or (G_isZhCNorZhTW() == false and v.areaShow == 2) or (G_isZhCNorZhTW() == true and v.areaShow == 1) then
                local temp = G_clone(v)
                temp.id = k
                table.insert(ret, temp)
            end
        end
    end

    local function sortFunc(a,b)
        if a and b and a.sort and b.sort then
            return a.sort < b.sort
        end
    end
    table.sort(ret,sortFunc)

    return ret
end

function playerVoApi:getCardPropList(cid)
    local cardCfg = self:getBusinessCardCfg(cid)
    local pTb = cardCfg.prop
    local nameList, idList = {}, {}
    for k, v in pairs(pTb) do
        local pInfo = {p={}}
        pInfo.p[v]=1
        local pFormat = FormatItem(pInfo)[1]

        local ownNum = bagVoApi:getItemNumId(pFormat.id)
        table.insert(nameList, pFormat.name.." "..getlocal("ac_allianceshare_lab11", {ownNum, 1}))
        table.insert(idList, 1)
    end
    return nameList, idList, pTb
end

function playerVoApi:getCardStatus(cid)
    local ret
    if playerVo.piclist2 and playerVo.piclist2[2] then
        ret = playerVo.piclist2[2][cid]
    end
    return ret
end

-- 名片属性
function playerVoApi:getCardUseAtt(shipType)
    local usingCard = self:getUsingCard()
    local tb = {}
    if usingCard then
        local cfg = self:getBusinessCardCfg(usingCard)
        if cfg and cfg.attr then
            for k,v in pairs(cfg.attr) do
                local cfg=vipVoApi:getSVIPCfg("businessCardAttr")[v]
                if cfg.shipType == 0 then -- 全体船生效的
                    if tb[cfg.attr] then
                        tb[cfg.attr] = tb[cfg.attr] + cfg.value
                    else
                        tb[cfg.attr]=cfg.value
                    end
                elseif G_checkIsSameNumber(shipType, cfg.shipType) then
                    if tb[cfg.attr] then
                        tb[cfg.attr] = tb[cfg.attr] + cfg.value
                    else
                        tb[cfg.attr]=cfg.value
                    end
                end
            end
        end
    end
    return tb
end

function playerVoApi:addCardSp(parent, cid, cd, ptb)
    local params = ptb or {}
    if cid and (params.isShow == true or cd == 0 or (cd and cd > 0 and base.serverTime < cd)) then
        local cardPicStr = "public/player/businessCard/player_card_"..cid..".jpg"
        if not(params.isBig) then
            cardPicStr = "public/player/businessCard/player_card_info_"..cid..".jpg"
        end
        local pos = params.pos or getCenterPoint(parent)
        local anchorPoint = params.anchorPoint or ccp(0.5, 0.5)
        local childNum = params.childNum or 0
        local layerNum = params.layerNum or nil
        local touchNum = params.touchNum
        local callFunc = params.callFun

        local cardSp = G_addSp_noPlist(parent, cardPicStr, pos, {anchorCcp=anchorPoint, childNum=childNum,layerNum=layerNum,touchNum=touchNum,callFun=callFunc})

        if cid == "c1" or cid == "c2" then
            -- 特效
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerCardEff.plist") -- 头像特效

            local effPosMap = {
                c1={pos=ccp(G_getW(cardSp)/2, 0), anchorCcp=ccp(0.5, 0)}, 
                c2={}
            }
            if effPosMap[cid] then
                local pos = effPosMap[cid].pos or getCenterPoint(cardSp)
                local anchor = effPosMap[cid].anchorCcp or ccp(0.5, 0.5)
                local effSp = G_addOneEff(cardSp, pos, 9, "playerCard_eff_"..cid.."_", {startIdx=0,anchorCcp=anchor,delay=0.1,childNum=1,isblend=false})
                if not(params.isBig) then
                    effSp:setScaleX(G_getW(cardSp)/G_getW(effSp))
                    effSp:setScaleY(G_getH(cardSp)/(G_getH(effSp)))
                else
                    effSp:setScale(2.0)
                end
                if cid == "c2" then
                    G_addOneEff(effSp, getCenterPoint(effSp), 14, "playerCard_eff_c2_glow", {startIdx=0,anchorCcp=ccp(0.5, 0.5),delay=0.1,childNum=-1,isblend=false})
                end
            end
        elseif cid == "c3" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerCardEff2.plist")
            self:addCardEff_c3(cardSp, params)
         elseif cid == "c4" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerCardEff2.plist")
            self:addCardEff_c4(cardSp, params)
         elseif cid == "c5" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerCardEff3.plist")
            self:addCardEff_c5(cardSp, params)
         elseif cid == "c6" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerCardEff3.plist")
            self:addCardEff_c6(cardSp, params)
        end

        return cardSp
    end
end

function playerVoApi:addCardEff_c3(parent, params)

    local bgWidth, bgHeight = G_getW(parent), G_getH(parent)

    local commonScale = 1
    local posTb1 = {ccp(125, bgHeight-185-100), ccp(440, bgHeight-250-100), ccp(266, bgHeight-185-100)}
    if params and params.isBig == true then
        commonScale = 1.15
        posTb1 = {ccp(125, bgHeight-315-40), ccp(520, bgHeight-370-40), ccp(315, bgHeight-275-40)}
    end

    -- 左侧蝙蝠
    local effSp1 = G_addOneEff(parent, ccp(posTb1[1].x, posTb1[1].y), 9, "playerCard_eff_c3_1_", {startIdx=0,anchorCcp=ccp(0.5, 0.5),delay=0.1,childNum=1,isblend=false,scale=commonScale})

    -- 右侧侧蝙蝠
    local effSp2 = G_addOneEff(parent, ccp(posTb1[2].x, posTb1[2].y), 9, "playerCard_eff_c3_1_", {startIdx=0,anchorCcp=ccp(0.5, 0.5),delay=0.1,childNum=1,isblend=false,scale=commonScale})
    effSp2:setFlipX(true)

    -- 光圈
    local effSp3 = G_addOneEff(parent, ccp(posTb1[3].x, posTb1[3].y), 9, "playerCard_eff_c3_2_", {startIdx=0,anchorCcp=ccp(0.5, 0.5),delay=0.1,childNum=1,isblend=false,scale=commonScale})

    local posTb = {ccp(0, bgHeight-125-100), ccp(bgWidth, bgHeight-165-100), ccp(bgWidth, bgHeight-205-100), ccp(bgWidth, bgHeight-125-100), ccp(0, bgHeight-75-100), ccp(bgWidth, bgHeight-10-100), ccp(0, bgHeight+30-100), ccp(0, bgHeight-215-100), ccp(0, bgHeight-165-100),}

    if params and params.isBig == true then
        posTb = {ccp(0, bgHeight-255-40), ccp(bgWidth, bgHeight-305-40), ccp(bgWidth, bgHeight-355-40), ccp(bgWidth, bgHeight-260-40), ccp(0, bgHeight-195-40), ccp(bgWidth, bgHeight-120-40), ccp(0, bgHeight-90-40), ccp(0, bgHeight-365-40), ccp(0, bgHeight-305-40),}
    end

    local actionRotateTb = {3,-3,5,-5,-5,3,3,3,-3}

    for k, v in pairs(posTb) do
        -- 树枝
        local treeSp = G_addSp(parent, posTb[k], "playerCard_eff_c3_3_"..(k-1)..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=0, scale=commonScale})

        local acRotate1 = CCRotateTo:create(1, actionRotateTb[k])
        local acRotate2 = CCRotateTo:create(1, 0)
        local acSeq = CCSequence:createWithTwoActions(acRotate1, acRotate2)
        treeSp:runAction(CCRepeatForever:create(acSeq))
    end
end

function playerVoApi:addCardEff_c4(parent, params)
    if G_isNull(parent) == true then
        return
    end

    local designWidth = 640
    local designHeight = 1136
    local designCardHeight = 741
    local parentWidth = G_getW(parent)
    local parentHeight = G_getH(parent)
    local isBig = params and params.isBig == true
    local c4OffsetX = params and params.c4OffsetX or 0
    local c4OffsetY = params and params.c4OffsetY or 0
    local parentContainer = parent:getParent()
    local containerHeight = (G_isNull(parentContainer) == false) and G_getH(parentContainer) or parentHeight
    local visibleHeight = isBig and designCardHeight or math.min(parentHeight, containerHeight)
    local xScale = parentWidth / designWidth
    local yScale = isBig and 1 or (visibleHeight / designCardHeight)

    local function getCardPos(baseX, baseTopY)
        -- 需求坐标基于640*1136，大卡保持原始换算，小卡按可视区域缩放，避免在聊天面板cell中被裁切
        local localX = baseX * xScale
        local localY = (designHeight - baseTopY) * yScale
        return ccp(localX + c4OffsetX, localY + c4OffsetY)
    end

    -- 名片glow：320,608（以640*1136为基准）
    G_addOneEff(parent, getCardPos(320, 608), 10, "playerCard_eff_c4_2_", {startIdx=1, anchorCcp=ccp(0.5, 0.5), delay=0.1, childNum=1, isblend=false})

    -- 落叶左侧：40,555
    G_addOneEff(parent, getCardPos(40, 555), 10, "playerCard_eff_c4_1_", {startIdx=1, anchorCcp=ccp(0.5, 0.5), delay=0.1, childNum=1, isblend=false})

    -- 落叶右侧：625,505，水平翻转，缩放70%
    local rightLeaf = G_addOneEff(parent, getCardPos(625, 505), 10, "playerCard_eff_c4_1_", {startIdx=1, anchorCcp=ccp(0.5, 0.5), delay=0.1, childNum=1, isblend=false, scale=0.7})
    if G_isNull(rightLeaf) == false then
        rightLeaf:setFlipX(true)
    end
end

function playerVoApi:addCardEff_c5(parent, params)
    if G_isNull(parent) == true then
        return
    end

    local isBig = params and params.isBig == true
    local c5OffsetX = params and params.c5OffsetX or 0
    local c5OffsetY = params and params.c5OffsetY or 0
    local baseTopY = isBig and 582 or 591
    local effScale = isBig and 2 or 2 * 0.825
    local parentWidth = G_getW(parent)
    local parentHeight = G_getH(parent)
    local cardTopY = isBig and 285 or 378
    local effPos = ccp(parentWidth * 0.5 + c5OffsetX, parentHeight - (baseTopY - cardTopY) + c5OffsetY)

    G_addOneEff(parent, effPos, 20, "playerCard_eff_c5_1_", {startIdx=1, anchorCcp=ccp(0.5, 0.5), delay=0.1, childNum=1, isblend=false, scale=effScale})
end

function playerVoApi:addCardEff_c6(parent, params)
    if G_isNull(parent) == true then
        return
    end

    local designWidth = 640
    local parentWidth, parentHeight = G_getW(parent), G_getH(parent)
    local isBig = params and params.isBig == true
    local effScale = isBig and 1 or 0.85
    local xScale = parentWidth / designWidth
    local cardTopY = isBig and 285 or 378
    -- 以下参数只控制小弹窗中的名片特效，大名片不受影响
    -- 横向位置以父节点中心为基准进行收紧：1表示保持原位置，数值越小越靠近中间
    local smallHorizontalScale = 0.9

    -- 以下偏移量只控制小弹窗横向位置：X正数向右、负数向左
    -- 右侧落叶，动画文档基准位置为(520, 515)
    local smallRightLeafOffsetX = 0
    -- 左侧落叶，动画文档基准位置为(80, 750)
    local smallLeftLeafOffsetX = 30 + (params and params.c6LeftLeafOffsetX or 0)
    -- 月亮和月亮glow共用此偏移，动画文档基准位置为(148, 442)
    local smallMoonOffsetX = 0

    local function getCardPos(designX, designTopY, smallOffsetX)
        -- 参考c5：以名片在640*1136设计稿中的顶部为基准，按特效与名片顶部的相对高度换算
        local localY = parentHeight - (designTopY - cardTopY)
        if not isBig then
            -- 小弹窗横向按实际父节点宽度换算，并以中心为基准向内收紧
            local localX = designX * xScale
            localX = parentWidth * 0.5 + (localX - parentWidth * 0.5) * smallHorizontalScale
            return ccp(localX + (smallOffsetX or 0), localY)
        end
        return ccp(designX * xScale, localY)
    end

    -- glow和孔明灯10帧，2秒播放一个循环
    G_addOneEff(parent, getCardPos(180, 848), 10, "playerCard_eff_c6_g1_", {startIdx=1, anchorCcp=ccp(0.5, 0.5), delay=0.2, childNum=1, scale=effScale,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    G_addOneEff(parent, getCardPos(575, 827), 10, "playerCard_eff_c6_g2_", {startIdx=1, anchorCcp=ccp(0.5, 0.5), delay=0.2, childNum=1, scale=effScale,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    G_addOneEff(parent, getCardPos(520, 590), 10, "playerCard_eff_c6_kmd_", {startIdx=1, anchorCcp=ccp(0.5, 0.5), delay=0.2, childNum=1,  scale=effScale,blendInfo={GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA}})

    -- 落叶1秒一个循环，在整体2秒周期内播放两次
    -- 大弹窗左侧落叶单独缩小10%，只调整大小，不改变原位置
    local leftLeafScale = (isBig and 1.2 or 1.2) * effScale
    G_addOneEff(parent, getCardPos(520, 515, smallRightLeafOffsetX), 10, "playerCard_eff_c6_ly_", {startIdx=1, anchorCcp=ccp(0.5, 0.5), delay=0.1, childNum=1, scale=2 * effScale,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    G_addOneEff(parent, getCardPos(70, 725, smallLeftLeafOffsetX), 10, "playerCard_eff_c6_ly_", {startIdx=1, anchorCcp=ccp(0.5, 0.5), delay=0.1, childNum=1,scale=leftLeafScale,blendInfo={GL_SRC_ALPHA,GL_ONE}})

    local moonPos = getCardPos(148, 442, smallMoonOffsetX)
    G_addSp(parent, moonPos, "playerCard_eff_c6_yl.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, scale=effScale})
    local moonGlow = G_addSp(parent, moonPos, "playerCard_eff_c6_ylg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=0, opacity=255 * 0.25, scale=effScale})
    if G_isNull(moonGlow) == false then
        G_setBlendFunc(moonGlow, GL_SRC_ALPHA, GL_ONE)
        local fadeIn = CCFadeTo:create(1, 255)
        local fadeOut = CCFadeTo:create(1, 255 * 0.25)
        moonGlow:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(fadeIn, fadeOut)))
    end
end
------------------------------ 名片 ------------------------------
