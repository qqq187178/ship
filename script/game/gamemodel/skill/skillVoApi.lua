--技能的voapi
skillVoApi={
    allSkills={},--之前是根据配置中的位置来存储的，现在改成按照k来存储
    addPerTab=nil,
    changeTs=0,         --上次进行勋章兑换的时间戳
}

--初始化所有技能
function skillVoApi:init()
    require "luascript/script/game/gamemodel/skill/skillVo"
    for sid,cfg in pairs(playerSkillCfg.skillList) do
        local svo=skillVo:new(sid)
        svo:initWithData(0)
        self.allSkills[sid]=svo
    end
end

--更新技能数据
function skillVoApi:update(lvTab)
    for sid,lv in pairs(lvTab) do
        if(sid=="buy_at")then
            self.changeTs=tonumber(lv)
        else
            local sVo=self.allSkills[sid]
            if(sVo)then
                sVo:initWithData(lv)
            end
        end
    end
end


--重置技能，退还消耗的荣誉勋章
function skillVoApi:reset(callback)
    local function onRequestEnd(fn,data)
        if base:checkServerData(data)==true then
            for sid,sVo in pairs(self.allSkills) do
                sVo:initWithData(0)
            end
            if(callback)then
                callback()
            end
        end
    end
    socketHelper:resetSkill(onRequestEnd)
end

--获取所有技能的skillVo
function skillVoApi:getAllSkills()
    return self.allSkills
end

--根据sid获取某个技能在某个等级的的加成数值
--param id: 技能ID
--param lv: 技能等级，不传的话默认取技能当前等级的加成数
function skillVoApi:getSkillAddPerById(id,lv)
    if(lv==nil)then
        lv=self.allSkills[id].level
    end
    --加速道具技能特殊处理
    if(id=="s301")then
        local skillValue=self.allSkills[id].cfg.skillValue
        if lv > 1 then
            return skillValue*(lv-1)
        else
            return 0
        end
    end
    if(self.allSkills[id])then
        local skillValue=self.allSkills[id].cfg.skillValue
        if(skillValue)then
            return skillValue*lv
        elseif(self.allSkills[id].cfg.getNewSkill)then
            local abilityID=self.allSkills[id].cfg.getNewSkill
            require "luascript/script/config/gameconfig/abilityCfg"
            local aCfg=abilityCfg[abilityID]
            if(aCfg and aCfg[lv])then
                return aCfg[lv].value1,aCfg[lv].value2
            else
                return 0
            end
        else
            return 0
        end
    else
        return 0
    end
end

--获取技能加成数值的文字表示，主要是该加百分号的加百分号
function skillVoApi:getSkillAddPerStrById(id,lv)
    if(lv==nil)then
        lv=self.allSkills[id].level or 0
    end
    --加速道具技能特殊处理
    if(id=="s301")then
        local skillValue=self.allSkills[id].cfg.skillValue
        if lv > 1 then
            return skillValue*(lv-1)
        else
            return 0
        end
    end
    if(self.allSkills[id])then
        local skillValue=self.allSkills[id].cfg.skillValue
        if(skillValue)then
            local attributeType=self.allSkills[id].cfg.attributeType
            if(attributeType and (attributeType==201 or attributeType==202))then
                return skillValue*lv
            else
                return (skillValue*lv*100).."%"
            end
        elseif(self.allSkills[id].cfg.getNewSkill)then
            local abilityID=self.allSkills[id].cfg.getNewSkill
            require "luascript/script/config/gameconfig/abilityCfg"
            local aCfg=abilityCfg[abilityID]
            if(aCfg and aCfg[lv])then
                local value1=aCfg[lv].value1
                if(value1)then
                    value1=(value1*100).."%"
                end
                local value2=aCfg[lv].value2
                if(value2)then
                    value2=(value2*100).."%"
                end
                return value1,value2
            else
                return 0
            end
        else
            return 0
        end
    else
        return 0
    end
end

--获取某个技能升级需要的玩家等级
--param id: 技能的id
--param lv: 要升级到的等级，如果不传的话默认就是当前技能等级+1
--return 需要的等级数
function skillVoApi:getLvRequireByIdAndLv(id,lv)
    if(self.allSkills[id])then
        local lvRequire=self.allSkills[id].cfg.levelRequire
        if(lvRequire==nil)then
            return 0
        end
        if(lv)then
            return lvRequire*lv
        else
            local curLv=self.allSkills[id].level
            return lvRequire*(curLv + 1)
        end
    else
        return 0
    end
end

--获取某个技能升级需要的道具
--param id: 技能的id
--param lv: 要升级到的等级，如果不传的话默认就是当前技能等级+1
--return 一个table，table的key是各个道具的id，value是道具的数目
function skillVoApi:getPropRequireByIdAndLv(id,lv)
    if(self.allSkills[id])then
        local data=self.allSkills[id]
        local needProp
        local flag=false
        if(data.cfg.relationSkill)then          
            for k,relationID in pairs(data.cfg.relationSkill) do
                if(relationID~=id)then
                    local sVo=self.allSkills[relationID]
                    if(sVo.level>0)then
                        flag=true
                        break
                    end
                end
            end
        end
        if(flag)then
            needProp=self.allSkills[id].cfg.needPropID2
        else
            needProp=self.allSkills[id].cfg.needPropID1
        end
        local toLv
        if(lv)then
            toLv=lv
        else
            toLv=self.allSkills[id].level + 1
        end
        local result={}
        if(needProp)then
            for propID,paramTb in pairs(needProp) do
                local needNum=toLv*paramTb[1] + paramTb[2]
                result[propID]=needNum
            end
        end
        return result
    else
        return {}
    end
end

--返回技能等级最低的，相等则返回id较小的
function skillVoApi:getMinLvSkillId()
    local minID,minLv
    for sid,sVo in pairs(self.allSkills) do
        if(skillVoApi:checkCanUpgrade(sid)==0)then
            if(minLv==nil or sVo.level<minLv)then
                minID=sid
                minLv=sVo.level
            elseif(sVo.level==minLv)then
                if(tonumber(RemoveFirstChar(sid))<tonumber(RemoveFirstChar(minID)))then
                    minID=sid
                    minLv=sVo.level
                end
            end
        end
    end
    if minID and minLv then
        require "luascript/script/game/gamemodel/skill/skillVo"
        local sVo=skillVo:new(minID)
        sVo:initWithData(minLv)
        return sVo
    end
    return nil
end

--根据技能ID获取技能名称
function skillVoApi:getSkillNameById(id)
    return self.allSkills[id].cfg.name
end

function skillVoApi:getSkillLvById(id)
    if self.allSkills and self.allSkills[id] then
        return self.allSkills[id].level
    end
    return 0
end

--是否所有技能都是0级
function skillVoApi:getSkillIsAllZero()
    local isAllZero=true
    for sid,sVo in pairs(self.allSkills) do
        if sVo.level>0 then
            isAllZero=false
            break
        end
    end
    return isAllZero
end

--根据坦克的type获取分在该类坦克下的技能
--param tankType: 1,2,4,8是四种坦克，0是通用技能
function skillVoApi:getSkillListByType(tankType)
    local skillList={}
    for sid,sVo in pairs(self.allSkills) do
        if(sVo.cfg.skillType==tankType)then
            skillList[sid]=sVo
        end
    end
    return skillList
end

--检查某个技能是否可以升级
--param sid: 要升级的sid
--return 0: 可以升级
--return 1: 道具不足
--return 2: 等级不足
--return 3: 等级已满
--return 4: 前置技能等级不足
--return 5: 当前有另一个三级技能没有升满，无法开始升第二个三级技能
function skillVoApi:checkCanUpgrade(sid)
    local data=self.allSkills[sid]
    local maxLevel=skillVoApi:getSkillMaxLv(sid)
	local addValue = strategyCenterVoApi:getAttributeValue(13)
	if addValue and addValue > 0 and data.cfg.nblv == 1 then
		maxLevel = maxLevel + addValue
	end
    if(data.level>=maxLevel)then
        return 3
    end
    local needProp=skillVoApi:getPropRequireByIdAndLv(sid)
    for pid,num in pairs(needProp) do
        local numID=tonumber(RemoveFirstChar(pid))
        if(bagVoApi:getItemNumId(numID)<num)then
            return 1
        end
    end
    local lvNeed=skillVoApi:getLvRequireByIdAndLv(sid)
    local playerLv = playerVoApi:getPlayerLevel()
	if addValue and addValue > 0 and data.cfg.nblv == 1 and playerLv == playerVoApi:getMaxLvByKey("roleMaxLevel") then
		playerLv = playerLv + addValue
	end
    if(playerLv<lvNeed)then
        return 2
    end
    local needSkillID=data.cfg.needSkillID
    if(needSkillID)then
        for sid,paramTb in pairs(needSkillID) do
            local preSkill=self.allSkills[sid]
            local needLv=(data.level + 1)*paramTb[1] + paramTb[2]
            if(preSkill.level<needLv)then
                return 4
            end
        end
    end
    if(data.cfg.relationSkill)then
        for k,relationID in pairs(data.cfg.relationSkill) do
            if(relationID~=sid)then
                local sVo=self.allSkills[relationID]
                if(sVo.level>0 and sVo.level<skillVoApi:getSkillMaxLv(relationID))then
                    return 5
                end
            end
        end
    end
    return 0
end

--获取某个技能最多可以升多少级
--return 该技能可以升几级
--return 升级总共需要的道具数目
function skillVoApi:getSkillUpLv(sid)
    local data=self.allSkills[sid]
    local maxLv=math.min(playerVoApi:getPlayerLevel(),skillVoApi:getSkillMaxLv(sid))
    local addValue = strategyCenterVoApi:getAttributeValue(13)
	if addValue and addValue > 0 and data.cfg.nblv == 1 and playerVoApi:getPlayerLevel() == playerVoApi:getMaxLvByKey("roleMaxLevel") then
		maxLv = maxLv + addValue
	end
    local result=maxLv - data.level
    local needProp
    local flag=false
    if(data.cfg.relationSkill)then          
        for k,relationID in pairs(data.cfg.relationSkill) do
            if(relationID~=sid)then
                local sVo=self.allSkills[relationID]
                if(sVo.level>0)then
                    flag=true
                    break
                end
            end
        end
    end
    if(flag)then
        needProp=self.allSkills[sid].cfg.needPropID2
    else
        needProp=self.allSkills[sid].cfg.needPropID1
    end
    local minPropLv=result
    for propID,paramTb in pairs(needProp) do
        local a=paramTb[1]
        local b=paramTb[2]
        local propNumID=tonumber(RemoveFirstChar(propID))
        for x=1,minPropLv do
            --根据公式计算出来的，升x级需要的道具数目, a(l+1)+b+a(l+2)+b+a(l+3)+b+...+a(l+x)+b<=n
            local propNum=a*data.level*x + a*x*x/2 + a*x/2 + b*x
            if(propNum>bagVoApi:getItemNumId(propNumID))then
                minPropLv=x - 1
                break
            end
        end
    end
    local resultProp={}
    for propID,paramTb in pairs(needProp) do
        local a=paramTb[1]
        local b=paramTb[2]
        local propNum=a*data.level*minPropLv + a*minPropLv*minPropLv/2 + a*minPropLv/2 + b*minPropLv
        resultProp[propID]=propNum
    end
    result=minPropLv
    local minNeedSLv=result
    local needSkillID=data.cfg.needSkillID
    if(needSkillID)then
        for sid,paramTb in pairs(needSkillID) do
            local a=paramTb[1]
            local b=paramTb[2]
            for x=1,minNeedSLv do
                local needLv=a*(data.level + x) + b
                if(self.allSkills[sid].level<needLv)then
                    minNeedSLv=x - 1
                    break
                end
            end
        end
    end
    result=minNeedSLv
    --如果minNeedSLv比minPropLv小，那么升级所需的道具就得重新用新的等级重新算一下
    if(result<minPropLv)then
        resultProp={}
        for propID,paramTb in pairs(needProp) do
            local a=paramTb[1]
            local b=paramTb[2]
            local propNum=a*data.level*result + a*result*result/2 + a*result/2 + b*result
            resultProp[propID]=propNum
        end
    end
    return result,resultProp
end

--根据技能ID获取技能图标
--有些新技能图标是拼起来的
function skillVoApi:getSkillIconById(sid)
    local data=self.allSkills[sid]
    local skillIcon=CCSprite:createWithSpriteFrameName(data.cfg.background)
    if(data.cfg.frame and data.cfg.frame ~= "")then
        local frame=CCSprite:createWithSpriteFrameName(data.cfg.frame)
        frame:setPosition(getCenterPoint(skillIcon))
        skillIcon:addChild(frame)
    end
    if(data.cfg.picture and data.cfg.picture ~= "")then
        local picture=CCSprite:createWithSpriteFrameName(data.cfg.picture)
        picture:setPosition(getCenterPoint(skillIcon))
        skillIcon:addChild(picture)
    end
    if(data.cfg.mark and data.cfg.mark ~= "")then
        local mark=CCSprite:createWithSpriteFrameName(data.cfg.mark)
        mark:setPosition(skillIcon:getContentSize().width*0.75,skillIcon:getContentSize().height/4)
        skillIcon:addChild(mark)
    end
    return skillIcon
end

--获取技能的最大等级
function skillVoApi:getSkillMaxLv(sid)
    local maxLvByRole
    local playerMaxLv=playerVoApi:getMaxLvByKey("roleMaxLevel")
    local lvRequire=self.allSkills[sid].cfg.levelRequire
    if(lvRequire)then
        maxLvByRole=math.floor(playerMaxLv/lvRequire)
    end
    local needSkillID=self.allSkills[sid].cfg.needSkillID
    if(needSkillID)then
        for needID,paramTb in pairs(needSkillID) do
            local needMax=skillVoApi:getSkillMaxLv(needID)
            local tmpMax=math.floor(needMax - paramTb[2])/paramTb[1]
            if(maxLvByRole==nil or maxLvByRole>tmpMax)then
                maxLvByRole=tmpMax
            end
        end
    end
    if(maxLvByRole)then
        return math.min(self.allSkills[sid].cfg.maxLevel,maxLvByRole)
    else
        return self.allSkills[sid].cfg.maxLevel
    end
end

--当前是否可以兑换道具
--param pid: 要兑换的道具，目前只有p3302
function skillVoApi:checkPropCanChange(pid)
    if(playerSkillCfg.getPropList[pid]==nil or playerSkillCfg.getPropList[pid].coolDown==nil)then
        return false
    end
    local cdTime=tonumber(playerSkillCfg.getPropList[pid].coolDown)
    if(self.changeTs==nil or self.changeTs + cdTime<=base.serverTime)then
        return true
    else
        return false
    end
end

--获取兑换道具的CD时间
--param pid: 要兑换的道具，目前只有p3302
function skillVoApi:getChangeCD(pid)
    if(playerSkillCfg.getPropList[pid]==nil or playerSkillCfg.getPropList[pid].coolDown==nil or self.changeTs==nil)then
        return 0
    end
    return self.changeTs + playerSkillCfg.getPropList[pid].coolDown
end

--升级技能
--param sid: 要升级的技能ID，s101，s102
--param targetLv: 要升到的目标等级
function skillVoApi:upgrade(sid,targetLv,callback)
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if(callback)then
                callback()
            end
            if chapterTaskVoApi then
                chapterTaskVoApi:addTaskProgressByType("jq12")
            end
            local skillCfg=playerSkillCfg.skillList[sid]
            if skillCfg.nblv==3 then
                -- 1:玩家名称  2:活动名称 3:等级 4:奖励 5:技能名称
                local params = {key="skillUpgradeMessage",param={{playerVoApi:getPlayerName(),1},{skillCfg.name,5},{targetLv,3}}}
                chatVoApi:sendUpdateMessage(41,params)
            end
        end
    end
    local numID=tonumber(RemoveFirstChar(sid))
    if(targetLv==nil)then
        targetLv=self.allSkills[sid].level + 1
    end
    socketHelper:upgradeSkill(numID,targetLv,onRequestEnd)
end



--自动升级
function skillVoApi:autoUpgrade(tabIdx, callback)
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if(callback)then
                callback()
            end
            if chapterTaskVoApi then
                chapterTaskVoApi:addTaskProgressByType("jq12")
            end
            if sData and sData.data and sData.data.skills then
                for k,v in pairs(sData.data.skills) do
                    local skillCfg=playerSkillCfg.skillList[k]
                    if skillCfg.nblv==3 then
                        -- 1:玩家名称  2:活动名称 3:等级 4:奖励 5:技能名称
                        local params = {key="skillUpgradeMessage",param={{playerVoApi:getPlayerName(),1},{skillCfg.name,5},{v,3}}}
                        chatVoApi:sendUpdateMessage(41,params)
                    end
                end
            end
        end
    end
    socketHelper:autoUpdateSkill(tabIdx, onRequestEnd)
end

--道具兑换
function skillVoApi:changeProp(pid,callback)
    local function onRequestEnd(fn,data)
        if base:checkServerData(data)==true then
            --兑换接口里面没反时间戳，所以前台自己写一下
            if(self:checkPropCanChange(pid))then
                self.changeTs=base.serverTime
            end
            local costGems=playerSkillCfg.getPropList[pid].costGem
            if(costGems and costGems>0)then
                playerVoApi:setGems(playerVoApi:getGems() - costGems)
            end
            if(callback)then
                callback()
            end
        end
    end
    socketHelper:skillGetProp(pid,onRequestEnd)
end

function skillVoApi:getHigherLevelNums(lv)
    local num = 0
    for sid,sVo in pairs(self.allSkills) do
        if sVo and sVo.level >= lv then
            num = num + 1
        end
    end
    return num
end

function skillVoApi:clear()
    if self.allSkills~=nil then
        for k,v in pairs(self.allSkills) do
            self.allSkills[k]=nil
        end
        self.allSkills=nil
    end
    self.allSkills={}
    self.addPerTab=nil
    self.changeTs = nil
end
