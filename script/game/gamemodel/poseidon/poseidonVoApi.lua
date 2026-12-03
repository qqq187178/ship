poseidonVoApi = {
	info = {},
	props = {},	-- 系统道具
	alliancebuff = {},
	oldLvArr = {},	-- 初始化的等级 用来刷新等级 避免多次刷新
    isBuff = false,  -- 是否有buff生效中
    stats = {}       -- 抽奖状态
}

function poseidonVoApi:clear()
	if self == nil then
		do return end
	end
end

function poseidonVoApi:isOpen()
	return base.poseidonSwitch == 1
end

function poseidonVoApi:isCanEnter(isShowTips)
	if self:isOpen() == false then
		if isShowTips then
			G_showTipsDialog(getlocal("backstage180"))
		end
		return false
	end
	local openLv = self:getOpenLv()
	if playerVoApi:getPlayerLevel() < openLv then
		if isShowTips then
			G_showTipsDialog(getlocal("elite_challenge_unlock_level", {openLv}))
		end
		return false
	end
	return true
end

--主入口界面(舰队编制)
function poseidonVoApi:showMainDialog(layerNum,isOpenBs)
	if self:isCanEnter(true) == true then
		poseidonVoApi:requestInit(function()
			-- self:initLineStateArr()
			require "luascript/script/game/scene/gamedialog/poseidon/poseidonMainDialog"
			-- require "luascript/script/game/scene/gamedialog/shipFormation/shipFMPlanPointCfg"
			local td = poseidonMainDialog:new(layerNum,isOpenBs)
		    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("sample_build_name_126"), true, layerNum)
		    sceneGame:addChild(dialog, layerNum)
		end)
	end
end

--装备详情主界面
function poseidonVoApi:showEquipDialog(layerNum,ePos)
    require "luascript/script/game/scene/gamedialog/poseidon/poseidonEquipDialog"
    layerNum = layerNum + 1 
    local td = poseidonEquipDialog:new(layerNum,ePos)
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("poseidon_equip_name" ..ePos), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

function poseidonVoApi:isOpen2( )
	if not self:isOpen() then
		return false
	end

	local openLv = self:getOpenLv()
	return playerVoApi:getPlayerLevel() >= openLv
end

--获取基础战略开启等级
function poseidonVoApi:getOpenLv()
	local cfg = self:getPoseidonCfg()
	return cfg.openLevel
end

--获取战略中心的配置
function poseidonVoApi:getPoseidonCfg()
	if self.poseidonCfg == nil then
		G_requireLua("config/gameconfig/poseidonCfg")
		self.poseidonCfg = poseidonCfg
	end
	return self.poseidonCfg
end

function poseidonVoApi:getPoseidonCfgByKey(key)
    local cfg = self:getPoseidonCfg()
    if cfg  then
        if key then
            return cfg[key]
        else
            return cfg
        end
    end
    return nil
end

function poseidonVoApi:getSkillCfg(skillId,slv,isMax)
    local skillList = self:getCfg("skillList")
	if not skillList then return  end
	local skData = skillList[skillId]
	if not skData then return  end
    slv = isMax and SizeOfTable(skData) or slv
    local skCfg = skData[slv]
    return skCfg
end

function poseidonVoApi:getSkillDesc(skillId,pos,isMax,slv)
	local params = {}
    local slv = slv or poseidonVoApi:getpdnSkillLevel(pos)
    if slv == 0 and not isMax then
        return getlocal("alien_tech_used_status_3")
    end
	local skCfg = self:getSkillCfg(skillId,slv,isMax)
    if not skCfg then return  end
	local values = skCfg.vl
    local vtb = G_clone(values)
   

    local valuesType = skCfg.vlType
	for key, value in pairs(valuesType) do
		if value == 1 then 		--百分比型参数
			params[key] = values[key]	
		elseif value == 2 then   --数值型参数
			params[key] = values[key]
		elseif value == 5 then   --属性
			params[key] = getlocal("property_"..values[key])
		elseif value == 3 then   --战舰类型（1/2/4/8/0=战列舰/潜艇/护卫舰/航母/全体）
			params[key] = getlocal("ac_hllx_ship_name"..values[key])
		elseif value == 4 then   --技能id  攻击目标

		end
	end

	for key, value in pairs(valuesType) do --计算完然后添加百分号
		if value == 1 then 
			params[key] = params[key] * 100 .. "%%"
		end
	end

    if skCfg.et then
        local etiem = math.floor(skCfg.et / 3600)
        table.insert(params,etiem)
    end

    if skCfg.p then
        local item = FormatItem(skCfg.p)[1]
        table.insert(params,item.num)
    end
   
	local desc = getlocal("poseidon_skill_desc_type" .. skCfg.sType,params)
    -- if skCfg.sType == 13 then
    --     -- poseidon_skill_desc_type13="我方联盟成员在{1}属性增加{2}%持续{3}小时,消耗x道具",
    --     desc = getlocal("poseidon_skill_desc_type" .. skCfg.sType,{vtb[3],vtb[2],vtb[1]})
    -- end
    if skCfg.p then
        local item = FormatItem(skCfg.p,nil,true)[1]
        desc = string.gsub(desc,"x",item.name)
    end
	return desc
end

function poseidonVoApi:getSkillDesc1111111(skillId)
	local params = {}
	local skillList = self:getCfg("skillList")
	if not skillList then return  end
	local skCfg = skillList[skillId]
	if not skCfg then return  end
	local values = skCfg.values
	local valuesType = skCfg.valuesType
	for key, value in pairs(valuesType) do
		if value == 1 then 		--百分比型参数
			params[key] = values[key]	
		elseif value == 2 then   --数值型参数
			params[key] = values[key]
		elseif value == 3 then   --属性
			params[key] = getlocal("property_"..values[key])
		elseif value == 4 then   --战舰类型（1/2/4/8/0=战列舰/潜艇/护卫舰/航母/全体）
			params[key] = getlocal("ac_hllx_ship_name"..values[key])
		elseif value == 5 then   --技能id

		end
	end

	for key, value in pairs(valuesType) do --计算完然后添加百分号
		if value == 1 then 
			params[key] = params[key] * 100 .. "%%"
		end
	end

	local desc = getlocal("ship_formation_attr_des" .. skCfg.des,params)
	return desc
end


function poseidonVoApi:getSkillName(skillId)
    return getlocal("poseidon_skill_name_" .. skillId)
end

function poseidonVoApi:getSkillIcon(skillId)
    return "poseidon_skill_" .. skillId .. ".png"
end

function poseidonVoApi:getBuffIcon(skillId)
    return "poseidon_skill_buff_" .. skillId .. ".png"
end

--更新数据
function poseidonVoApi:initData(data,noReward)
	if data then
		local poseidon = data.poseidon
        if not noReward then
            if data.reward then
                FormatItem2(data.reward,true,true)
            end
        end

        if data.alliancebuff then       --军团buff
            self.alliancebuff = data.alliancebuff
        end

		if poseidon then
			if poseidon.info then
				self.info = poseidon.info
                self:setIsBuff()
			end
			-- 系统道具
			if poseidon.props then
				self.props = poseidon.props
			end

            if poseidon.stats then
				self.stats = poseidon.stats
                eventDispatcher:dispatchEvent("poseidon.message",{type = "lottery"})
			end
		end
	end
end

function poseidonVoApi:refreshBuildShowPoseidon()
    local obj = buildings:getBaseBuildingObject(126)
    if obj and obj.refreshPoseidonShow then
        obj:refreshPoseidonShow()
    end
end

--获得各位置品阶
function poseidonVoApi:getPoseidonBuildState()
    local temp = {}
    for i =1,5 do
        local data = poseidonVoApi:getpdnEquipDataByPos(i)
        if data then
            if data[3] > 0  then 
                temp[i] = data[3] + 1
            end
        end
    end
    return temp
end

--获得军团buff道具
function poseidonVoApi:checkAlliancebuff()
    -- self.alliancebuff = {b = {0.05,"dmg"},t = base.serverTime + 1000000}
    if SizeOfTable(self.alliancebuff) then
        if self.alliancebuff.t and base.serverTime < self.alliancebuff.t then
            return self.alliancebuff
        end
    end
end

function poseidonVoApi:getpdnEquipDataByPos(pos)
	if self.info[pos] and SizeOfTable(self.info[pos]) > 0 then
        return self.info[pos]
    else
        return nil
    end
end

function poseidonVoApi:isFirst()
    -- return true
	if SizeOfTable(self.info) == 0 then
        return true
    else
        return false
    end
end

--获得正在生效中的buff
function poseidonVoApi:getPoseidonBuff()
    local temp = {}
    local skillAs = self:getCfg("skillAs")
    for k, v in pairs(self.info) do
        if SizeOfTable(v) > 0  then
            -- v[4] = {2127837605,base.serverTime + 10000}
           if v[4] and v[4][1] and v[4][2] then
                local cdtmie,cxtime = v[4][1],v[4][2]
                if cxtime > base.serverTime then
                    if skillAs[k] and skillAs[k].cs then
                        local buff = {}
                        local skillId = skillAs[k].cs
                        local eq = v[3] < 1 and 1 or v[3]
                        local skCfg = self:getSkillCfg(skillId,eq)
                        if skCfg and skCfg.sType ~= 2 and skCfg.sType ~= 13 then   --获得祝福礼盒和军团增益的过滤掉
                            buff.buyId = 0
                            buff.propId = 9000+k
                            buff.name = self:getSkillDesc(skillId,k,nil,eq)
                            buff.time = cxtime
                            buff.type = 9000+k
                            buff.icon = self:getBuffIcon(skillId)
                            buff.sid = 0
                            table.insert(temp,buff)
                        end
                    end
                end
           end
        end
    end

    local buffData = poseidonVoApi:checkAlliancebuff()
    if buffData then
        local buff = {}
        buff.buyId = buffData.b[1]*100
        local str = getlocal("property_".. buffData.b[2])
        buff.name = getlocal("poseidon_skill_jt_buff",{str,buffData.b[1] * 100})
        buff.type=9006
        buff.time = buffData.t
        buff.propId = 9006
        buff.icon = "poseidon_skill_buff_s505.png"
        buff.sid = 0
        table.insert(temp,buff)
    end
    return temp
end

function poseidonVoApi:getpdnSkillLevel(pos)
	if self:getpdnEquipDataByPos(pos) then
        return self.info[pos][2]
    else
        return 0
    end
end

function poseidonVoApi:getpdnBigImage(pos,quality)
    if not pos or quality < 1 then return end
	-- return "public/poseidon/poseidonBigImage/poseidon_equip_pos" .. pos .. "_" .. quality .. ".png"
	return "poseidon_equip_pos" .. pos .. "_" .. quality .. ".png"
end

function poseidonVoApi:getEiconFrame(pos)
    if not pos then return end
    local quality = 0
    local data = self:getpdnEquipDataByPos(pos)
    if data then
        quality = data[3]
    end
    local posY = {199,0,213,171,200}
	return "poseidon_equip_icon" .. pos .. "_" .. quality .. ".png",posY[pos]
end

-- 1 可升级 2可突破 3已达最大等级
function poseidonVoApi:getpdnEquipState(pos)
    local upgradeList = self:getCfg("upgradeList")
    local upCfg = upgradeList[pos]
    local maxSp = self:getCfg("maxSp")
    if not upgradeList or not upCfg then
        return 3,upCfg[SizeOfTable(upCfg)]
    end
    local data = self:getpdnEquipDataByPos(pos)
    if not data then
        return 1,upCfg[1]
    elseif data[3] and data[3] >= maxSp then
        return 3,upCfg[SizeOfTable(upCfg)]
    elseif data[2] then
        local lv = data[2]
        if lv <= 0 then
            return 1,upCfg[1]
        end
        local cfg = upCfg[lv]
        local q = math.floor(lv / 10)       --还未突破
        if data[3] and data[3] < q then
            return 2,cfg
        else
            local max = lv + 1
            max = max > SizeOfTable(upCfg) and SizeOfTable(upCfg) or max
            return 1,upCfg[max]
        end
    end
end

function poseidonVoApi:getpdnExpByPos(pos)
    local lv,exp = 0,0
    local data = self:getpdnEquipDataByPos(pos)
    local upgradeList = self:getCfg("upgradeList")
    local upCfg = upgradeList[pos]
    local maxLevel = #upCfg
    if data then
        exp= data[1]
        lv = data[2]
    end
    local curCfg = upCfg[lv] or upCfg[1]
    local nlv = lv + 1
    local nextLv = nlv > maxLevel and maxLevel or nlv
    local nextCfg = upCfg[nlv] or {exp = 0}
    local maxExp = nextCfg.exp - curCfg.exp
    maxExp = maxExp <= 0 and upCfg[1].exp or maxExp
    local curExp = exp - curCfg.exp
    curExp = curExp < 0 and exp or curExp
    return lv,curExp,maxExp
end


--获得升级需要的道具
function poseidonVoApi:getUpCostItem(pos)
    local state,cfg = self:getpdnEquipState(pos)
    if state == 1 then
        local upgradePropList = self:getCfg("upgradePropList")
        if self:isFirst() then
            upgradePropList = self:getCfg("firstUpPropList")
        end
        local upCost = upgradePropList[pos]
        local prop = FormatItem(upCost,nil,true)
        return prop
    elseif state == 2 then
        local prop = FormatItem(cfg.spn,nil,true)
        return prop
    end
end

function poseidonVoApi:getLotteryCostItem()
    local temp = {}
    local drawGem = self:getCfg("drawGem")
    local tDrawGem = self:getCfg("tDrawGem")

    local drawProp = self:getCfg("drawProp")
    local dprop = FormatItem(drawProp,nil,true)[1]
    local tdprop = G_clone(dprop)  -- 十连抽需要10倍道具
    tdprop.num = tdprop.num * 10  -- 假设配置里是单抽所需数量

    -- 获取当前拥有抽奖券数量
    local hasNum=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(dprop.key)))

    -- 按抽奖类型处理
    for i = 1,2 do  -- 1:单抽 2:十连抽
        local needPropNum = (i == 1) and dprop.num or tdprop.num
        if hasNum >= needPropNum then
            table.insert(temp, (i == 1) and dprop or tdprop)
        else
            table.insert(temp, FormatItem((i == 1) and {u={{gems=drawGem}}} or {u={{gems=tDrawGem}}},nil,true)[1])
        end
    end
    return temp
end

function poseidonVoApi:getOneKeyUpCostItem(pos)
    local able = true
    local oneNum = -1
    local temp = {}
    local costList = self:getUpCostItem(pos)
    for k, v in pairs(costList) do
        local pnum = playerVoApi:getResByrkey(v.key)
        if v.type == "pdn" then
            pnum = poseidonVoApi:getPropNum(v.key)
        end
        if pnum < v.num then
            able = false
            oneNum = 0
        end

        local canUseTimes = math.floor(pnum / (v.num or 1))
        temp[k] = canUseTimes

        if able then
            oneNum = (oneNum == -1) and canUseTimes or math.min(oneNum, canUseTimes)
        else
            temp[k] = 0
            oneNum = 0
        end
    end
    return oneNum, temp
end


function poseidonVoApi:getPropNum(key)
	local num = 0
	if self.props[key] then
		num = self.props[key]
    else
         num = playerVoApi:getResByrkey(key)
	end
	return num
end

--升级
function poseidonVoApi:poseidon_upgrade(num,index,callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
        if ret == true then
        	if sData and sData.data then
        		self:initData(sData.data)
        		if type(callback) == "function" then
        			callback(sData.data)
        		end
                local able = self:checkEqLvChange(index)
                if able then
                    eventDispatcher:dispatchEvent("poseidon.message",{type = "upgrade",pos = index})
                end
                eventDispatcher:dispatchEvent("poseidon.message",{type = "changeProp"})
        	end
        end
	end
	socketHelper:poseidon_upgrade(num,index,socketCallback)
end

function poseidonVoApi:getPower()
    local power = 0
    local psst = self:getCfg("psst")
    local upgradeList = self:getCfg("upgradeList")
    local skillAs = self:getCfg("skillAs")
    for k, v in pairs(skillAs) do
        local data = self:getpdnEquipDataByPos(k)
        if data then
            if data[2] > 0 then
                local cfg = upgradeList[k][data[2]]
                if cfg.st then
                    power = power + cfg.st 
                end
            end
            if data[3] > 0 then
                local eq = data[3] 
                if psst[k] and psst[k][eq] then
                    power = power + psst[k][eq]
                end
            end
        end
    end
    return power
end


function poseidonVoApi:checkEqLvChange(pos)
    local isChange = false
    local newLv  = self:getpdnSkillLevel(pos)
    if newLv ~= self:getEquipLvBuyPos(pos) then
        isChange = true
        self:setEquipLvBuyPos(pos,newLv)
    end
    return isChange
end


function poseidonVoApi:poseidon_advance(index,callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
        if ret == true then
        	if sData and sData.data then
        		self:initData(sData.data)
        		if type(callback) == "function" then
        			callback(sData.data)
        		end
                eventDispatcher:dispatchEvent("poseidon.message",{type = "advance",pos = index})
                eventDispatcher:dispatchEvent("poseidon.message",{type = "changeProp"})
                self:refreshBuildShowPoseidon()
        	end
        end
	end
	socketHelper:poseidon_advance(index,socketCallback)
end

function poseidonVoApi:poseidon_useskill(index,callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
        if ret == true then
        	if sData and sData.data then
        		self:initData(sData.data)
        		if type(callback) == "function" then
        			callback()
        		end
        	end
        end
	end
	socketHelper:poseidon_useskill(index,socketCallback)
end

--请求初始化数据接口
function poseidonVoApi:requestInit(callback)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
        if ret == true then
        	if sData and sData.data then
        		self:initData(sData.data)
        		if type(callback) == "function" then
        			callback()
        		end
        	end
        end
	end
	socketHelper:poseidon_get(socketCallback)
end


-- 建筑可见等级限制
function poseidonVoApi:getShowBuildLevel()
    local cfg = self:getPoseidonCfg()
	return cfg.showLv
end


function poseidonVoApi:getCfg(key)
    local cfg = self:getPoseidonCfg()
    if cfg then
        if key then
            return cfg[key]
        else
            return cfg
        end
    end
    return nil
end

function poseidonVoApi:getCoreSkillUnLock(pos)
	local data = self:getpdnEquipDataByPos(pos)
	if data and data[3] > 0  then
        return true,data[3]
    else
        return false,1
    end
end

--是否在CD中
function poseidonVoApi:getCoreSkillTime(pos)
	local data = self:getpdnEquipDataByPos(pos)
    if data and data[4] then
        local cdtmie,cxtime = data[4][1],data[4][2]
        if base.serverTime < cdtmie then
            return data[4]
        end
    end
end

function poseidonVoApi:setEquipLvBuyPos(pos,lv)
    self.oldLvArr[pos] = lv or 0
end

function poseidonVoApi:getEquipLvBuyPos(pos)
    return self.oldLvArr[pos] or 0
end

function poseidonVoApi:reset(pos,lv)
    self.oldLvArr = {}
end

--获得各位置品阶
function poseidonVoApi:setIsBuff()
    for i =1,5 do
        local data = poseidonVoApi:getpdnEquipDataByPos(i)
        if data and data[4] then
            local cdtmie,cxtime = data[4][1],data[4][2]
            if cxtime and base.serverTime < cxtime then
                self.isBuff = true
                break
            end
        end
    end
end

function poseidonVoApi:checkIsBuff()
    return self.isBuff or false
end

--检查突破的前置条件是否满足
function poseidonVoApi:checkIsTP(cfg)
	if not cfg then return false end
    if cfg.pre and cfg.preLv then
        local data = self:getpdnEquipDataByPos(cfg.pre)
        if data and data[3] >= cfg.preLv then
            return true
        end
    else
        return true
    end
end

-- 检查开关
function poseidonVoApi:checkSwitchOpen()
    return G_checkSwitchOpen("poseidonSwitch")
end

--直购界面
function poseidonVoApi:showLotterSD(layerNum,callback)
	require "luascript/script/game/scene/gamedialog/poseidon/poseidonLotterySD"
	local td = poseidonLotterySD:new()
    local initData = {
        layerNum = layerNum,
        titleStr ="",
        noTouch = true,
        dataTb = {
			callback = callback,
		}
    }
    td:init(initData)
end

function poseidonVoApi:getLotteryNum()
    local drawLimit = self:getCfg("drawLimit")
    if self.stats and self.stats.c then
        drawLimit =  drawLimit - self.stats.c
    end
    drawLimit = drawLimit < 0 and 0 or drawLimit
    return drawLimit
end

function poseidonVoApi:getTotalLotteryNum()
    local num = 0
    if self.stats and self.stats.v then
        num =  self.stats.v
    end
    return num
end

function poseidonVoApi:getDrawProRewardNum()
    local cur = 0
    local max = 0 
    local tnum = self:getTotalLotteryNum()
    local needNum = self:getCfg("needNum")
    return tnum,needNum
end

function poseidonVoApi:getCanRewardNum()
    local rnum = 0
    local cur,max = self:getDrawProRewardNum()
    if cur >= max then
        rnum = math.floor(cur / max)
    end
    return rnum
end

function poseidonVoApi:resetLotteryNum()
    if self.stats and self.stats.t then
        if self.stats.t < G_getWeeTs(base.serverTime) then
            if self.stats.c then
                self.stats.c = 0
            end
        end
    end
end

--道具列表
function poseidonVoApi:showPropListNode(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/poseidon/poseidonPropNode"
	local td = poseidonPropNode:new(layerNum)
	local dialog = td:init(layerNum,parent)
	return dialog
end

function poseidonVoApi:getPropList()
	local isAdd = false
	local temp = {}
	local cfg = self:getCfg('upProp')
	local rd = FormatItem(cfg,nil,true)
	for key, value in pairs(rd) do
		value.num = self:getPropNum(value.key)
		isAdd = false
		table.insert(temp,{value = value,isAdd = isAdd})
	end
	return temp
end

-------------------------------------------------------------------------------------------------------------------------------------------



