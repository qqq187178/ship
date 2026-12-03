--战术组件
tacticalVoApi=
{
	initFlag = false,           --是否已经初始化数据
	tacticalTb=nil,				--组件位集合
	chipFragmentTb = nil,       --芯片碎片集合

	exp = 0,                    --组件经验
	tpNumTb = {},


	lastGetTs = nil,--上一次获取资源的时间
	getTimes = nil,--已获取资源的次数集合{2,3}--其中2是钻石当天的获取次数  3是稀土当天的获取次数
    
    lastUpPos = nil,--上次升级的槽位

    autoSellFragmentId = nil,--自动分解的碎片的iD
	autoMoreNum = nil,--自动分解的碎片数量

	
    taskInfo = nil,--未开始探宝的任务信息
	--邀请探宝
	sendChatTs = nil,--最近一次将探宝邀请信息发送到军团聊天中的时间戳(发送时间间隔为1分钟)

	----自己的探宝信息
	lotteryRewardTb = nil,--待领取的奖励
	lotteryTimes = nil,
	lotteryResetTs = nil,
	
	lotteryInfo = nil,--当前探宝的信息
	lotteryHelperTb = nil,--当前探宝时的协助探宝者信息

	lotReLog = nil,

	----协助别人探宝信息
	helpedReward = nil,
	helpLotteryTb = nil,--协助探宝队列
	helpLotteryTimes = nil,--当天可协助探宝次数

	----玩家行动点信息
	acPoint = nil,--行动点数量
    acReward = nil,--行动点兑换奖励信息{1,0,1} 1 已领取  0 未领取


    require "luascript/script/config/gameconfig/componentCfg",
    require "luascript/script/config/gameconfig/comShopCfg"
}

--切换服务器清理数据
function tacticalVoApi:clear()
	self:removeRewardLayer()
	self.initFlag = false
	self.tacticalTb = nil
	self.chipFragmentTb = nil

	self.exp = 0
	self.tpNumTb = {}

	self.lastGetTs = nil
	self.getTimes = nil

	self.lastUpPos = nil

	self.autoSellFragmentId = nil
	self.autoMoreNum = nil


	self.taskInfo = nil
	self.sendChatTs = nil

	self.lotteryRewardTb = nil
	self.lotteryTimes = nil
	self.lotteryResetTs = nil
	
	self.lotteryInfo = nil
	self.lotteryHelperTb = nil

	self.lotReLog = nil

	self.helpedReward = nil
	self.helpLotteryTb = nil
	self.helpLotteryTimes = nil

	self.acPoint = nil
    self.acReward = nil
end

--功能是否开启：0：未开启 1：开启 2：等级不足
function tacticalVoApi:isOpen()
    if base.tacticalSwitch == 1 then
        local openLevel=self:getPermitLevel()
        local playerLv=playerVoApi:getPlayerLevel()
        if playerLv<openLevel then
            return 2,openLevel
        end
        return 1
    end
    return 0
end

function tacticalVoApi:isShow()
	if base.tacticalSwitch == 1 then
        local showLevel=self:getShowLevel()
        local playerLv=playerVoApi:getPlayerLevel()
        if playerLv<showLevel then
            return 2,showLevel
        end
        return 1
    end
    return 0
end

function tacticalVoApi:getPermitLevel()
    return componentCfg.openLevel
end

--显示等级
function tacticalVoApi:getShowLevel()
	return componentCfg.expectLevel
end

--获取资源获取数量的配置
function tacticalVoApi:getGetNumCfg()
	return comShopCfg.comNumCfg
end

----------------芯片配置相关----------------

--芯片的最大品质
function tacticalVoApi:getMaxQuality()
	if self:checkChipColor6IsOpen() == true then
		return 6
	end
	return 5
end

function tacticalVoApi:getChipActiveCost(tPos,chipIndex)
	local cfg = componentCfg.unlock[tPos][chipIndex]
	return cfg[3],cfg[4]
end

--得到某组件位某位置对应芯片解锁等级、芯片ID
function tacticalVoApi:getFirstUnlockChip(tPos,chipIndex)
	local cfg = componentCfg.unlock[tPos][chipIndex]
	return cfg[1],cfg[2]
end

function tacticalVoApi:getChipCfgById(chipId)
	if chipId and chipId ~= 0 then
		return componentCfg.chip[chipId]
	end
	return nil
end

--获得芯片的加成属性
function tacticalVoApi:getChipAddTbById(chipId)
	local chipCfg = self:getChipCfgById(chipId)
	if chipCfg then
		return chipCfg.attAll
	end
	return nil
end

----------------组件位等级配置相关----------------

function tacticalVoApi:getMaxLevel()
	return SizeOfTable(componentCfg.exp)
end

--组件位升级所需要的经验值
function tacticalVoApi:getUpgradeNeedExp(upLv)
	if upLv and upLv > 0 and upLv <= SizeOfTable(componentCfg.exp) then
		return componentCfg.exp[upLv] 
	end
	return componentCfg.exp[SizeOfTable(componentCfg.exp)]
end

--根据等级获得组件位的加成属性
function tacticalVoApi:getAddAttTbByLv(lv)
	if lv > 0 and lv <= SizeOfTable(componentCfg.attAlone) then
		return componentCfg.attAlone[lv]
	end
	return nil
end

--根据星阶获得组件位的加成属性
function tacticalVoApi:getAddAttTbByStarAndRank(star,rank)
	local cfgStar,cfgRank
	if rank == 0 then
		cfgStar = star--n星0阶从componentCfg.starAlone[n]中取最大位置的值
		cfgRank = 0
	else
		cfgStar = star + 1--n星m阶从componentCfg.starAlone[n]中取m位置的值
		cfgRank = rank
	end
	if cfgStar > 0 and cfgStar <= SizeOfTable(componentCfg.starAlone) then
		local rankTb = componentCfg.starAlone[cfgStar]
		if cfgRank == 0 then--0阶的配置
			return rankTb[SizeOfTable(rankTb)]
		elseif cfgRank <= SizeOfTable(rankTb) then
			return rankTb[cfgRank]
		end
	end
	return nil
end

--根据等级、星阶获得组件位的加成属性
function tacticalVoApi:getAddPosAttTb(lv,star,rank)
	local attTb = {}
    local lvAttTb = self:getAddAttTbByLv(lv)
    if lvAttTb then
    	for k,v in pairs(lvAttTb) do
    		if v then
                if attTb[k] then
					attTb[k] = attTb[k] + v
				else
					attTb[k] = v
				end
    		end
    	end
    end
    local starAttTb = self:getAddAttTbByStarAndRank(star,rank)
    if starAttTb then
    	for k,v in pairs(starAttTb) do
    		if v then
                if attTb[k] then
					attTb[k] = attTb[k] + v
				else
					attTb[k] = v
				end
    		end
    	end
    end
    return attTb
end

--组件位最大星级
function tacticalVoApi:getMaxStar()
	-- return SizeOfTable(componentCfg.star)
	local maxStar = 5
	if base.componentMaxStarSwitch == 1 then
		maxStar = 6
	end
	return maxStar
end

--得到当前星级最大星阶数
function tacticalVoApi:getMaxRankByStar(star)
	return SizeOfTable(componentCfg.star[star+1])-1
end

--组件位升星/升阶消耗
function tacticalVoApi:upStarCost(star,rank)
	local cfgStar,cfgRank
	if rank == 0 then
		cfgStar = star--n星0阶从componentCfg.star[n]中取最大位置的值
		cfgRank = 0
	else
		cfgStar = star + 1--n星m阶从componentCfg.star[n]中取m位置的值
		cfgRank = rank
	end
	if cfgStar > 0 and cfgStar <= SizeOfTable(componentCfg.star) then
		local starTb = componentCfg.star[cfgStar]
		if cfgRank == 0 then--0阶的配置
			return starTb[SizeOfTable(starTb)]
		elseif cfgRank <= SizeOfTable(starTb) then
			return starTb[cfgRank]
		end
	end
	return nil
end

function tacticalVoApi:getChipFragmentCfgById(fragmentId)
	if fragmentId then
		return componentCfg.debris[fragmentId]
	end
	return nil
end

function tacticalVoApi:getChipFragmentColorById(fragmentId)
	if fragmentId and componentCfg.debris[fragmentId] then
		return componentCfg.debris[fragmentId].color
	end
	return nil
end

--分解芯片碎片可获得
function tacticalVoApi:sellFragmentCanGet(fragmentId)
	local fragmentCfg = self:getChipFragmentCfgById(fragmentId)
	if fragmentCfg and fragmentCfg.resolve then
		return {tac=fragmentCfg.resolve}
	end
	return {}
end

--根据道具类型返回道具获取方式的组织格式
function tacticalVoApi:getListByPtype(pType)
	local getList = {}
	if pType == "exp" then--经验 
		table.insert(getList,{"tactical",1})--资源获取
		table.insert(getList,{"tactical",2})--分解芯片碎片
	elseif pType == "r1" then
		table.insert(getList,{"tactical",2})--分解芯片碎片
	else
		table.insert(getList,{"tactical",3})--分解芯片碎片
	end
	table.insert(getList,{"tactical",4})--刺激探宝
	
	return getList
end


function tacticalVoApi:getAddValueInfo(attType)
	-- 属性:troopsAdd 带兵量,first 先手值,hp 血量,dmg 伤害,accuracy 命中,evade 闪避,crit 暴击,anticrit 免疫暴击,arp 击破,armor 防护,critDmg 爆伤,decritDmg 韧性
    local name,pic,picBg
    if attType == "troopsAdd" then--带兵量
        pic = "buffIcon_troopAdd.png"
        name = "player_boom_troops_name"
        picBg = "blueBg.png"
    elseif attType == "first" then--先手值
        pic = "buffIcon_firstValue.png"
        name = "firstValue"
        picBg = "blueBg.png"
    elseif attType == "hp" then--血量
        pic = "pro_ship_life.png"
        name = "tankBlood"
    elseif attType == "dmg" then--攻击/伤害
        pic = "pro_ship_attack.png"
        name = "tankAtk"
    elseif attType == "accuracy" then--命中
        pic = "skill_01.png"
        name = "sample_skill_name_101"
    elseif attType == "evade" then--机动/闪避
        pic = "skill_02.png"
        name = "sample_skill_name_102"
    elseif attType == "crit" then--暴击
        pic = "skill_03.png"
        name = "sample_skill_name_103"
    elseif attType == "anticrit" then--装甲/免疫暴击
        pic = "skill_04.png"
        name = "sample_skill_name_104"
    elseif attType == "arp" then--击破
        pic = "attributeARP.png"
        name = "accessory_prop_name_1"
    elseif attType == "armor" then--防护
        pic = "attributeArmor.png"
        name = "accessory_prop_name_2"
    elseif attType == "critDmg" then--爆伤
        pic = "skill_110.png"
        name = "property_critDmg"
    elseif attType == "decritDmg" then--韧性
        pic = "skill_111.png"
        name = "property_decritDmg"
    end
    return name,pic,picBg 
end

--对加成属性中的类型进行排序，显示使用,返回排序后的类型集合
function tacticalVoApi:getTypeTbBysortAddValueTb(valueTb)
	local typeTb = {}
    -- 属性:troopsAdd 带兵量,first 先手值,hp 血量,dmg 伤害,accuracy 命中,evade 闪避,crit 暴击,anticrit 免疫暴击,arp 击破,armor 防护,critDmg 爆伤,decritDmg 韧性
    if valueTb.troopsAdd then--带兵量
    	table.insert(typeTb,"troopsAdd")
    end
    if valueTb.first then--先手值
    	table.insert(typeTb,"first")
    end
    if valueTb.hp then--血量
    	table.insert(typeTb,"hp")
    end
    if valueTb.dmg then--伤害
    	table.insert(typeTb,"dmg")
    end
    if valueTb.accuracy then--命中
    	table.insert(typeTb,"accuracy")
    end
    if valueTb.evade then--闪避
    	table.insert(typeTb,"evade")
    end
    if valueTb.crit then--暴击
    	table.insert(typeTb,"crit")
    end
    if valueTb.anticrit then--免疫暴击
    	table.insert(typeTb,"anticrit")
    end
    if valueTb.arp then--击破
    	table.insert(typeTb,"arp")
    end
    if valueTb.armor then--防护
    	table.insert(typeTb,"armor")
    end
    if valueTb.critDmg then--爆伤
    	table.insert(typeTb,"critDmg")
    end
    if valueTb.decritDmg then--韧性
    	table.insert(typeTb,"decritDmg")
    end
	return typeTb
end

function tacticalVoApi:getEffectCfg()
	return componentCfg.solder
end

function tacticalVoApi:getEffectCfgByIndex(eIndex)
	if eIndex > 0 and eIndex <= SizeOfTable(componentCfg.solder) then
		return componentCfg.solder[eIndex]
	end
	return nil
end

function tacticalVoApi:getEffectColorByIndex(eIndex)
	if eIndex == 2 then
		return G_ColorEquipGreen
	elseif eIndex == 3 then
		return G_ColorBlue
	elseif eIndex == 4 then
		return G_ColorPurple
	elseif eIndex == 5 then
		return G_ColorOrange
	end

	return G_ColorWhite
end

function tacticalVoApi:getNameColorByColor(color)
	if color == 2 then
		return G_ColorBlue
	elseif color == 3 then
		return G_ColorPurple
	elseif color == 4 then
		return G_ColorOrange
	elseif color == 5 then
		return G_ColorRed
	elseif color == 6 then
		return G_PropertyColor25
	end
	return G_ColorEquipGreen
end

function tacticalVoApi:getChipNameById(chipId)
	local chipCfg = self:getChipCfgById(chipId)
	if chipCfg then
        local nameStr = getlocal("tactical_chipName",{chipCfg.group,getlocal("tactical_chip_quality"..chipCfg.color),getlocal("tactical_chip_part"..chipCfg.step)})
	    local nameColor = self:getNameColorByColor(chipCfg.color)
	    return nameStr,nameColor
	end
    return ""
end

function tacticalVoApi:getChipFragmentNameById(fragmentId)
	local chipFragmentCfg = self:getChipFragmentCfgById(fragmentId)
	if chipFragmentCfg then
        local nameStr = getlocal("tactical_chipFragmentName",{chipFragmentCfg.group,getlocal("tactical_chip_quality"..chipFragmentCfg.color),getlocal("tactical_chip_part"..chipFragmentCfg.step)})
	    local nameColor = self:getNameColorByColor(chipFragmentCfg.color)
	    return nameStr,nameColor
	end
    return ""
end

function tacticalVoApi:getChipIconById(chipId,chipStatus,clickCallBack,priority)
	local chipCfg = self:getChipCfgById(chipId)
	if chipCfg then
		local function clickChip(object,fn,tag)
			PlayEffect(audioCfg.mouseClick)
	        if clickCallBack then
	        	clickCallBack(tag)
	        end
	    end
		local iconBg,addIcon
		local iconBgPic,iconPic = self:getChipPicById(chipId,chipStatus)
		local icon = CCSprite:createWithSpriteFrameName(iconPic)
		if chipStatus == -1 then-- -1 未解锁 0 已解锁 1 已激活
            iconBg = CCSprite:createWithSpriteFrameName(iconBgPic)
            addIcon = CCSprite:createWithSpriteFrameName("seMaster_lock.png")
		else
			iconBg = LuaCCSprite:createWithSpriteFrameName(iconBgPic,clickChip)
		    if priority and clickCallBack then
			    iconBg:setTouchPriority(priority) 
			end
		end
	    icon:setAnchorPoint(ccp(0.5,0.5))
	    icon:setPosition(ccp(iconBg:getContentSize().width/2,iconBg:getContentSize().height/2))
	    icon:setTag(1)
	    iconBg:addChild(icon)

	    if addIcon then
	    	addIcon:setAnchorPoint(ccp(0.5,0.5))
		    addIcon:setPosition(ccp(iconBg:getContentSize().width/2,iconBg:getContentSize().height/2))
		    addIcon:setTag(2)
		    iconBg:addChild(addIcon)
		end
	    return iconBg
	end
    return nil
end

function tacticalVoApi:getChipFragmentIconById(fragmentId,clickCallBack)
	local iconBgPic,iconPic = self:getChipFragmentPicById(fragmentId)
	if iconPic and iconBgPic then
		local function clickFragment(object,fn,tag)
			PlayEffect(audioCfg.mouseClick)
	        if clickCallBack then
	        	clickCallBack(tag)
	        end
	    end
        local iconBg = LuaCCSprite:createWithSpriteFrameName(iconBgPic,clickFragment)
		local icon = CCSprite:createWithSpriteFrameName(iconPic)
	    icon:setAnchorPoint(ccp(0.5,0.5))
	    icon:setPosition(ccp(iconBg:getContentSize().width/2,iconBg:getContentSize().height/2))
	    icon:setTag(1)
	    iconBg:addChild(icon)

	    local fragmentSp = CCSprite:createWithSpriteFrameName("alienWeapon_fragmentIcon.png")
        fragmentSp:setAnchorPoint(ccp(0,1))
        fragmentSp:setPosition(ccp(5,iconBg:getContentSize().height-5))
        iconBg:addChild(fragmentSp)
	    return iconBg
	end
    return CCSprite:createWithSpriteFrameName("giftBox.png")
end

function tacticalVoApi:getTacticalIconByPos(posIndex)
	return CCSprite:createWithSpriteFrameName("tactical_pos"..posIndex..".png")
end

--根据pType来获取道具的图片 pType == "r1" 元件核心 =="r2" 突破核心
function tacticalVoApi:getPropPic(pType)
	return "tactical_"..pType..".png"
end

function tacticalVoApi:getIconBgByColor(color)
	local iconBg
	if color == 2 then
        iconBg = "tactical_posBg_blue.png"
	elseif color == 3 then
        iconBg = "tactical_posBg_purple.png"
	elseif color == 4 then
        iconBg = "tactical_posBg_orange.png"
	elseif color == 5 then
        iconBg = "tactical_posBg_red.png"
	elseif color == 6 then
        iconBg = "tactical_posBg_colorful.png"
	else
        iconBg = "tactical_posBg_green.png"
	end
    return iconBg
end

function tacticalVoApi:getChipPicById(chipId,chipStatus)
	local chipCfg = self:getChipCfgById(chipId)
	if chipCfg then
		local icon,iconBg
		if chipStatus and chipStatus == 1 then
		    icon = "tactical_chip"..chipCfg.group.."_"..chipCfg.step..".png"
		    iconBg = self:getIconBgByColor(chipCfg.color)
		else
			icon = "tactical_chip"..chipCfg.step.."_gray.png"
			iconBg = "tactical_posBg_gray.png"
		end
		
		return iconBg,icon
	end
	return nil,nil
end

function tacticalVoApi:getChipFragmentPicById(fragmentId)
	local chipFragmentCfg = self:getChipFragmentCfgById(fragmentId)
	if chipFragmentCfg then
		local iconBg = self:getIconBgByColor(chipFragmentCfg.color)
		local icon   = "tactical_chip"..chipFragmentCfg.group.."_"..chipFragmentCfg.step..".png"
		return iconBg,icon
	end
	return nil,nil
end

function tacticalVoApi:update(tData)
	if tData then
		for i=1,11 do
			if tData["r"..i] then
				self.tpNumTb["r"..i] = tData["r"..i]
			end
		end
		if tData.star then--同阶星级(所有组件共同达到的星级)
		end
		if tData.strength then--强度
		end

		if tData.upslot then--上次升级的槽位
			self.lastUpPos = tData.upslot
		end

		if tData.exp then--经验
			self.exp = tData.exp
		end
        
        if self.getTimes==nil then
			self.getTimes={0,0}
		end
        if tData.drawcnt1 then--资源抽奖次数
			self.getTimes[2] = tData.drawcnt1
		end

		if tData.drawcnt2 then--金币抽奖次数
			self.getTimes[1] = tData.drawcnt2
		end

		if tData.day_at then--当日凌晨时间戳，跨天清数据以此为标识
			self.lastGetTs = tData.day_at
		end

		if tData.fragments then--碎片(key = num)
			self.chipFragmentTb = tData.fragments
		end
        
        if self.tacticalTb == nil then
	        self.tacticalTb = {}
	    end
        require "luascript/script/game/gamemodel/tactical/tacticalVo"
		for i=1,6 do
			local tVo = tacticalVo:new(i)
			if tData["cnent"..i] then--组件位{等级，星级，星阶，{芯片a,芯片b,芯片c}}
				tVo:initWithData(tData["cnent"..i])
			end
			self.tacticalTb[i] = tVo
		end

		if tData.treasure then
			self:initLotteryData(tData.treasure)
		end

		self.initFlag = true
	end
end


--获取基础数据
function tacticalVoApi:initData(callBack)
	local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            --base 中走同步
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:getTacticalData(onRequestEnd)
end

--是否已经初始化过数据了
function tacticalVoApi:checkIfInitData()
	return self.initFlag
end

function tacticalVoApi:getExp()
	return self.exp
end

function tacticalVoApi:setExp(nExp)
	if nExp then
		self.exp = nExp
	end
end

function tacticalVoApi:addExp(addExp)
	if addExp then
		self.exp = self.exp + addExp
	end
end

--根据pType来获取道具的数量 pType == "r1" 元件核心 =="r2" 突破核心
function tacticalVoApi:getPropNumByType(pType)
	return self.tpNumTb[pType] or 0
end

function tacticalVoApi:addPropNumByType(pType,addNum)
	if self.tData and self.tData[pType] then
		self.tpNumTb[pType] = self.tpNumTb[pType] + addNum
	end
end

function tacticalVoApi:getChipFragmentTbForShow(posIndex)
	local fragmentTb = {}
	if self.chipFragmentTb then
		for k,v in pairs(self.chipFragmentTb) do
			local fragmentCfg = self:getChipFragmentCfgById(k)
			if fragmentCfg and fragmentCfg.group == posIndex then
				table.insert(fragmentTb,{k,v,fragmentCfg})
			end
		end
        local function sortFunc(a,b)
            if a and b then
            	local aCfg = a[3]
            	local bCfg = b[3]
            	if aCfg and bCfg then
            		if aCfg.color == bCfg.color then
            			return aCfg.step < bCfg.step
            		end
	                return aCfg.color > bCfg.color
	            end
            end
        end
		table.sort(fragmentTb,sortFunc)
	end
	return fragmentTb
end

--根据芯片碎片id获取碎片数量
function tacticalVoApi:getChipFragmentNumById(fId)
	if self.chipFragmentTb and self.chipFragmentTb[fId] then
		return tonumber(self.chipFragmentTb[fId])
	end
	return 0
end

function tacticalVoApi:addChipFragmentNum(fId,addNum)
	if self.chipFragmentTb == nil then
		self.chipFragmentTb = {}
	end
	if self.chipFragmentTb[fId] == nil then
		self.chipFragmentTb[fId] = 0
	end
    self.chipFragmentTb[fId] = self.chipFragmentTb[fId] + addNum
end

--根据组件位的位置获取组件位信息
function tacticalVoApi:getTacticalVoByPos(tPos)
	if self.tacticalTb and self.tacticalTb[tPos] then
		return self.tacticalTb[tPos]
	end
	return nil
end

--根据组件ID获取组件是否装配
function tacticalVoApi:getTacticalIsAssembleById(tId)
	for k,v in pairs(self.tacticalTb) do
		for kk,vv in pairs(v.chipTb) do
			if vv == tId then
				return true
			end
		end
	end
	return false
end

--根据组件位的位置和芯片的位置来获取芯片Id+芯片状态
--tpos 组件位编号 cIndex 芯片编号
--返回值 芯片配置ID,芯片状态（-1 未解锁 0 已解锁 1 已激活）
function tacticalVoApi:getChipByPosAndIndex(tPos,cIndex)
	local tVo = self:getTacticalVoByPos(tPos)	
	if tVo then
		local chipId = tVo:getChipByIndex(cIndex)
		if chipId and chipId ~= 0 then
			return chipId,1--已激活
		end
		local unlockLv,chipId = tacticalVoApi:getFirstUnlockChip(tPos,cIndex)
		if unlockLv then
	        if unlockLv > tVo:getLevel() then--未解锁
	        	return chipId, -1, unlockLv
	        else
	        	return chipId, 0--已解锁
	        end
		end
	end
    return nil
end


function tacticalVoApi:getChipStatusById(chipId)
	local chipCfg = self:getChipCfgById(chipId)
	if chipCfg then
        return self:getChipByPosAndIndex(chipCfg.group, chipCfg.step)
	end
	return nil
end

function tacticalVoApi:getLastUpgradePos()
	if self.lastUpPos then
		return self.lastUpPos
	end
	return 1
end

--当前哪个位置可升级
function tacticalVoApi:upgradeStartPos()
	if self.lastUpPos then
		local startPosLv = self.lastUpPos + 1
		if startPosLv > 6 then
			startPosLv = 1
		end
		return startPosLv

	end
    return 1
end

--从起始位置升1级所需要的经验
function tacticalVoApi:upgradeStartPosNeedExp()
	local upPos = self:upgradeStartPos()
	local upLv,upStar,upRank = self:getUpBaseByPos(upPos)
	if upLv then--未升级到满级
        return self:getUpgradeNeedExp(upLv)
	end
	return nil
end

--得到某组件位当前的等级，星级，星阶等基础信息
function tacticalVoApi:getCurBaseByPos(tPos)
	local tVo = self:getTacticalVoByPos(tPos)
    if tVo then
    	return tVo:getLevel(),tVo:getStar(),tVo:getRank()
    end
    return 0,0,0
end

--获取某组件位可升的等级，星级，星阶等基础信息
function tacticalVoApi:getUpBaseByPos(tPos)
	local tVo = self:getTacticalVoByPos(tPos)
    local upLv,upStar,upRank
    if tVo then
    	local curLv = tVo:getLevel()
    	local curStar = tVo:getStar()
    	local curRank = tVo:getRank()
        if curLv < self:getMaxLevel() then
        	upLv = curLv + 1
        end
    	local maxStar = self:getMaxStar() --最大星级
    	if curStar < maxStar then
    		local curStarMaxRank = self:getMaxRankByStar(curStar) -- 当前星级下最高阶数
	    	if curRank < curStarMaxRank then
	    		upStar = curStar
	    		upRank = curRank + 1
	    	else
	    		upStar = curStar + 1
	    		upRank = 0
	    	end
        end
    else
    	upLv = 1
    	upStar = 0
    	upRank = 1
    end
    return upLv,upStar,upRank
end

--获得作用于全部出战部队的加成属性
function tacticalVoApi:getAddGlobalAttTb(tacticalTb)
	local attTb = {}
	local unlockEffectIndex = self:getUnlockEffectIndex(tacticalTb)
	local effectCfg = self:getEffectCfgByIndex(unlockEffectIndex)
	if effectCfg then
		for k,v in pairs(effectCfg) do
			if v then
				if attTb[k] then
					attTb[k] = attTb[k] + v
				else
					attTb[k] = v
				end
			end
		end
	end

	if tacticalTb then
		for k,v in pairs(tacticalTb) do
			if v then
				local chipTb = v:getChipTb()
				if chipTb then
					for k1,v1 in pairs(chipTb) do
						if v1 ~= 0 then
                            local chipAddTb = self:getChipAddTbById(v1)
                            if chipAddTb then
                                for k2,v2 in pairs(chipAddTb) do
                                	if v2 then
										if attTb[k2] then
											attTb[k2] = attTb[k2] + v2
										else
											attTb[k2] = v2
										end
									end
								end
                            end
						end
					end
				end
			end
		end
	end

    return attTb
end

function tacticalVoApi:getTroopsAdd()
	local troopsAdd = 0 --带兵量
	if self:isOpen() == 1 and self.tacticalTb then
		local globalAttTb = self:getAddGlobalAttTb(self.tacticalTb)
		if globalAttTb and globalAttTb.troopsAdd then
			troopsAdd = troopsAdd + globalAttTb.troopsAdd
		end
		local tVo,posAttTb
		for i=1,6 do
			tVo = self.tacticalTb[i]
			if tVo then
                posAttTb = self:getAddPosAttTb(tVo:getLevel(),tVo:getStar(),tVo:getRank())
                if posAttTb and posAttTb.troopsAdd then
                	troopsAdd = troopsAdd + posAttTb.troopsAdd
                end
			end
		end
		
	end
	return troopsAdd
end

--获取资源需要消耗的钻石或稀土(getType 获取消耗方式 1 钻石  2 稀土；index 第几个连抽)
function tacticalVoApi:getResourcesCost(getType,index)
	local num=self:getGetNumCfg()[getType][index]
	if self.getTimes==nil then
		self.getTimes={0,0}
	end 
	if self.lastGetTs and G_getWeeTs(base.serverTime) > self.lastGetTs then
		self.getTimes = {0,0}--当前的领取次数重置
	end
	local cfg
	if getType == 1 then
		cfg = comShopCfg.goldCost --钻石的抽取消耗
	elseif getType == 2 then
		cfg = comShopCfg.r5cost --稀土的抽取消耗
	end

	local maxTimes = SizeOfTable(cfg)
	local times=self.getTimes[getType] or 0
	if(getType==1 and index==2 and times==0)then
		times=1
	end
	local cost = 0
	local addCost= 0
	for i=1,num do
		if (times+i) > maxTimes then
			addCost = cfg[maxTimes]
		else
			addCost = cfg[times+i]
		end	
		cost = cost + addCost
	end
	return cost
end

--获得已解锁的同阶属性Index
function tacticalVoApi:getUnlockEffectIndex(tacticalTb)
	local unlockIndex = 0
	if tacticalTb then
		unlockIndex = SizeOfTable(self:getEffectCfg())
		local tVo,star
		for i=1,6 do
			tVo = tacticalTb[i]
			if tVo then
                star = tVo:getStar()
                if star == 0 then
                	return 0
				elseif star < unlockIndex then
					unlockIndex = star
				end
			else
				return 0
			end
		end
	end
	return unlockIndex
end

function tacticalVoApi:getMyUnlockEffectIndex()
	return self:getUnlockEffectIndex(self.tacticalTb)
end

function tacticalVoApi:getStrongByLv(lv)
    local posAttTb = self:getAddAttTbByLv(lv)
    if posAttTb then
		local troopsAdd = posAttTb.troopsAdd ~= nil and posAttTb.troopsAdd or 0 --带兵量
		local first = posAttTb.first ~= nil and posAttTb.first or 0 --先手值
		local hp = posAttTb.hp ~= nil and posAttTb.hp or 0 --血量,
		local dmg = posAttTb.dmg ~= nil and posAttTb.dmg or 0 --伤害,
		local accuracy = posAttTb.accuracy ~= nil and posAttTb.accuracy or 0 --命中,
		local evade = posAttTb.evade ~= nil and posAttTb.evade or 0 --闪避,
		local crit = posAttTb.crit ~= nil and posAttTb.crit or 0 --暴击,
		local anticrit = posAttTb.anticrit ~= nil and posAttTb.anticrit or 0 --免疫暴击,
		local arp = posAttTb.arp ~= nil and posAttTb.arp or 0 --击破,
		local armor = posAttTb.armor ~= nil and posAttTb.armor or 0 --防护,
		local critDmg = posAttTb.critDmg ~= nil and posAttTb.critDmg or 0 --爆伤,
		local decritDmg = posAttTb.decritDmg ~= nil and posAttTb.decritDmg or 0 --韧性
		local totalNum = troopsAdd+first+hp+dmg+accuracy+evade+crit+anticrit+arp+armor+critDmg+decritDmg
		if totalNum > 0 then
			return math.ceil((1+first/180)*(1+hp/4)*(1+dmg/4)*(1+accuracy/4)*(1+evade/4)*(1+crit/4)*(1+anticrit/4)*(1+arp/200)*(1+armor/200)*(1+critDmg/5)*(1+decritDmg/5)*10000/42)
		end
    end
    return 0
end

function tacticalVoApi:getStrongByStarRank(star,rank)
    local posAttTb = self:getAddAttTbByStarAndRank(star,rank)
    if posAttTb then
		local troopsAdd = posAttTb.troopsAdd ~= nil and posAttTb.troopsAdd or 0 --带兵量
		local first = posAttTb.first ~= nil and posAttTb.first or 0 --先手值
		local hp = posAttTb.hp ~= nil and posAttTb.hp or 0 --血量,
		local dmg = posAttTb.dmg ~= nil and posAttTb.dmg or 0 --伤害,
		local accuracy = posAttTb.accuracy ~= nil and posAttTb.accuracy or 0 --命中,
		local evade = posAttTb.evade ~= nil and posAttTb.evade or 0 --闪避,
		local crit = posAttTb.crit ~= nil and posAttTb.crit or 0 --暴击,
		local anticrit = posAttTb.anticrit ~= nil and posAttTb.anticrit or 0 --免疫暴击,
		local arp = posAttTb.arp ~= nil and posAttTb.arp or 0 --击破,
		local armor = posAttTb.armor ~= nil and posAttTb.armor or 0 --防护,
		local critDmg = posAttTb.critDmg ~= nil and posAttTb.critDmg or 0 --爆伤,
		local decritDmg = posAttTb.decritDmg ~= nil and posAttTb.decritDmg or 0 --韧性
		local totalNum = troopsAdd+first+hp+dmg+accuracy+evade+crit+anticrit+arp+armor+critDmg+decritDmg
		if totalNum > 0 then
			return math.ceil((1+first/180)*(1+hp/4)*(1+dmg/4)*(1+accuracy/4)*(1+evade/4)*(1+crit/4)*(1+anticrit/4)*(1+arp/200)*(1+armor/200)*(1+critDmg/5)*(1+decritDmg/5)*10000/42)
		end
    end
    return 0
end

function tacticalVoApi:getStrongByLvStarRank(lv,star,rank)
	if lv == 0 and star == 0 and rank == 0 then
		return 0
	end
	return self:getStrongByLv(lv) + self:getStrongByStarRank(star,rank)
end

function tacticalVoApi:getChipStrongByChipId(chipId)
	if chipId and chipId ~= 0 then
		local attTb = self:getChipAddTbById(chipId)
        if attTb then
        	local troopsAdd = attTb.troopsAdd ~= nil and attTb.troopsAdd or 0 --带兵量
			local first = attTb.first ~= nil and attTb.first or 0 --先手值
			local hp = attTb.hp ~= nil and attTb.hp or 0 --血量,
			local dmg = attTb.dmg ~= nil and attTb.dmg or 0 --伤害,
			local accuracy = attTb.accuracy ~= nil and attTb.accuracy or 0 --命中,
			local evade = attTb.evade ~= nil and attTb.evade or 0 --闪避,
			local crit = attTb.crit ~= nil and attTb.crit or 0 --暴击,
			local anticrit = attTb.anticrit ~= nil and attTb.anticrit or 0 --免疫暴击,
			local arp = attTb.arp ~= nil and attTb.arp or 0 --击破,
			local armor = attTb.armor ~= nil and attTb.armor or 0 --防护,
			local critDmg = attTb.critDmg ~= nil and attTb.critDmg or 0 --爆伤,
			local decritDmg = attTb.decritDmg ~= nil and attTb.decritDmg or 0 --韧性
			local totalNum = troopsAdd+first+hp+dmg+accuracy+evade+crit+anticrit+arp+armor+critDmg+decritDmg
			if totalNum > 0 then
				return math.ceil((1+first/180)*(1+hp/4)*(1+dmg/4)*(1+accuracy/4)*(1+evade/4)*(1+crit/4)*(1+anticrit/4)*(1+arp/200)*(1+armor/200)*(1+critDmg/5)*(1+decritDmg/5)*10000/7)
		    end
        end
    end
	return 0
end

function tacticalVoApi:getStrongTotal(tacticalTb)
	local strong = 0
	local unlockEffectIndex = self:getUnlockEffectIndex(tacticalTb)
	local effectCfg = self:getEffectCfgByIndex(unlockEffectIndex)
	if effectCfg then
		local troopsAdd = effectCfg.troopsAdd ~= nil and effectCfg.troopsAdd or 0 --带兵量
		local first = effectCfg.first ~= nil and effectCfg.first or 0 --先手值
		local hp = effectCfg.hp ~= nil and effectCfg.hp or 0 --血量,
		local dmg = effectCfg.dmg ~= nil and effectCfg.dmg or 0 --伤害,
		local accuracy = effectCfg.accuracy ~= nil and effectCfg.accuracy or 0 --命中,
		local evade = effectCfg.evade ~= nil and effectCfg.evade or 0 --闪避,
		local crit = effectCfg.crit ~= nil and effectCfg.crit or 0 --暴击,
		local anticrit = effectCfg.anticrit ~= nil and effectCfg.anticrit or 0 --免疫暴击,
		local arp = effectCfg.arp ~= nil and effectCfg.arp or 0 --击破,
		local armor = effectCfg.armor ~= nil and effectCfg.armor or 0 --防护,
		local critDmg = effectCfg.critDmg ~= nil and effectCfg.critDmg or 0 --爆伤,
		local decritDmg = effectCfg.decritDmg ~= nil and effectCfg.decritDmg or 0 --韧性
		local totalNum = troopsAdd+first+hp+dmg+accuracy+evade+crit+anticrit+arp+armor+critDmg+decritDmg
		if totalNum > 0 then
			strong = math.ceil((1+first/180)*(1+hp/4)*(1+dmg/4)*(1+accuracy/4)*(1+evade/4)*(1+crit/4)*(1+anticrit/4)*(1+arp/200)*(1+armor/200)*(1+critDmg/5)*(1+decritDmg/5)*10000/7)
	    end
	end

	if tacticalTb then
		local tVo
		for i=1,6 do
			tVo = tacticalTb[i]
			if tVo then
                strong = strong + self:getStrongByLvStarRank(tVo:getLevel(),tVo:getStar(),tVo:getRank())
			    
			    local chipTb = tVo:getChipTb()
				if chipTb then
					for k1,v1 in pairs(chipTb) do
						if v1 ~= 0 then
                            strong = strong + self:getChipStrongByChipId(v1)
						end
					end
				end
			end
		end
	end

	return strong
end

function tacticalVoApi:getMyStrongTotal()
	return self:getStrongTotal(self.tacticalTb)
end

--有组件可升级或升星阶
function tacticalVoApi:hasTacticalCanUp()
	if self:isOpen() == 1 then
		local upPos = self:upgradeStartPos()
		local upLv,upStar,upRank = self:getUpBaseByPos(upPos)
		if upLv then--未升级到满级
	        local upNeedExp = self:getUpgradeNeedExp(upLv)
	        if self.exp >= upNeedExp then
				do 
					return true,upPos
			    end
			end
		end
	end
	return false,nil
end

--有组件可升级或升星阶
function tacticalVoApi:hasTacticalCanUpStar()
	if self:isOpen() == 1 then		
		for i=1,6 do
			local upLv,upStar,upRank = self:getUpBaseByPos(i)
			if upStar and upRank then
	            local upCostTb = self:upStarCost(upStar,upRank)
	            local curLv,curStar,curRank = tacticalVoApi:getCurBaseByPos(i)
	            local isEnought = true
	            for k,v in pairs(upCostTb) do
	                if k == "levelLimit" then
	                    if curLv < v then--升级所需组件等级
	                    	isEnought = false
	                    	break
	                    end
	                else
	                    local hadNum = tacticalVoApi:getPropNumByType(k)
	                    if hadNum < v then
	                        isEnought = false
	                        break
	                    end
	                end
	            end
	            if isEnought == true then
	            	do 
		            	return true,i 
	                end
	            end
	        end
		end
	end
	return false,nil
end

function tacticalVoApi:hasTacticalChipCanUp(sIndex,eIndex)
	if self:isOpen() == 1 then
		local startIndex,endIndex = 1,6
		if sIndex and eIndex then
			startIndex = sIndex
			endIndex = eIndex
		end
		for i=startIndex,endIndex do
			for j=1,3 do
				local upFlag,chipId = self:checkIfChipCanUp(i,j)
				if upFlag == true and chipId then
					return true,chipId
				end
			end
		end
	end
	return false,nil
end

--某芯片是否可以升级 返回是否可以激活或进阶，以及可激活或进阶的芯片id
function tacticalVoApi:checkIfChipCanUp(tPos,chipIndex)
	local chipId,chipStatus = self:getChipByPosAndIndex(tPos,chipIndex)
	local costFragmentId,costFragmentNum
	if chipStatus == 1 then
		local chipCfg = self:getChipCfgById(chipId)
        if chipCfg.needDebris and chipCfg.needNum then--激活或进阶消耗的芯片碎片的id和数量
            costFragmentId = chipCfg.needDebris
            costFragmentNum = chipCfg.needNum
        end
    elseif chipStatus == 0 then
    	costFragmentId,costFragmentNum = self:getChipActiveCost(tPos,chipIndex)
	end
	if costFragmentId and costFragmentNum then
		local hadNum = self:getChipFragmentNumById(costFragmentId)
        if hadNum >= costFragmentNum then
        	return true,chipId
        end
    end
    return false,nil
end

--芯片激活或进阶后自动分解的芯片碎片 costFragmentId 碎片id，autoCostNum 自动分解的碎片数量
function tacticalVoApi:getFragmentAutoGetReward(costFragmentId,autoCostNum)
	if costFragmentId and autoCostNum > 0 then
		local autoGet=self:sellFragmentCanGet(costFragmentId)
	    autoGet=FormatItem(autoGet)
	    for k,v in pairs(autoGet) do
	    	v.num = v.num * autoCostNum
	    end
		return autoGet
	end
	return nil
end

-- 整理战斗界面补给舰信息数据格式
function tacticalVoApi:formatBattleTactical(data)
	local retTb = {}
	if data then
		require "luascript/script/game/gamemodel/tactical/tacticalVo"
		for k,v in pairs(data) do
			retTb[k] = 0
			if v~=0 then
				local voTb = {}
				local tb1 = Split(v,",")
				for i=1,SizeOfTable(tb1) do
					local tb = Split(tb1[i],"-")
					local vo = tacticalVo:new()
					local chipTb = {0,0,0}
					if tb[4] ~= "0" then
						chipTb[1] = tb[4]
					end
					if tb[5] ~= "0" then
						chipTb[2] = tb[5]
					end
					if tb[6] ~= "0" then
						chipTb[3] = tb[6]
					end
					vo:initWithData({tb[1],tb[2],tb[3],chipTb})
				    voTb[i] = vo
				end	
				retTb[k] = voTb			
			end
		end
	end
	return retTb
end

--返回战报中用的图标
function tacticalVoApi:getTacticalIconForReport(tPos,tVo)
	local posBg = CCSprite:createWithSpriteFrameName("tactical_main_pos_bg.png")

	local posIcon = self:getTacticalIconByPos(tPos)
	posIcon:setScale(0.75)
    posIcon:setAnchorPoint(ccp(0.5,0.5))
    posIcon:setPosition(ccp(posBg:getContentSize().width/2,posBg:getContentSize().height/2+8))
    posBg:addChild(posIcon,1)

	local mLevel=0--等级
	local mStar=0
	local mRank=0--突破
	if tVo then
		mLevel=tVo:getLevel()
		mStar=tVo:getStar()
		mRank=tVo:getRank()
	end
	local lvLb = GetTTFLabel(G_LV()..mLevel,18)
    lvLb:setAnchorPoint(ccp(1,0))
    lvLb:setPosition(ccp(posBg:getContentSize().width - 5,45))
    posBg:addChild(lvLb,2)

	local iconSize = 40
    local maxNum = 3
    local posX,posY = (posBg:getContentSize().width - iconSize * maxNum)/2 + iconSize/2,iconSize/2 + 5
	for i=1,maxNum do
		local chipId,chipStatus
		if tVo then
		    chipId = tVo:getChipByIndex(i)
		end
		if chipId and chipId ~= 0 then
			chipStatus = 1--已激活
		else
			local unlockLv,chipIdCfg = self:getFirstUnlockChip(tPos,i)
			chipId = chipIdCfg
			if unlockLv and mLevel >= unlockLv then
				chipStatus = 0--已解锁
		    else--未解锁
	        	chipStatus = -1
			end
		end
		local chipIcon = self:getChipIconById(chipId,chipStatus)
		if chipIcon then
			chipIcon:setAnchorPoint(ccp(0.5,0.5))
			chipIcon:setScale((iconSize-2)/chipIcon:getContentSize().width)
			chipIcon:setPosition(ccp(posX,posY))
			posBg:addChild(chipIcon,2+i)
        end
		posX = posX + iconSize
	end


	--星级
    iconSize = 18
    maxNum = self:getMaxStar()
    posX,posY = (posBg:getContentSize().width - iconSize * maxNum)/2 + iconSize/2,posBg:getContentSize().height - iconSize/2 - 4
    local starPic,starSp
    for s=1,maxNum do
        starSp = tolua.cast(posBg:getChildByTag(100+s),"CCSprite")
        if starSp then
            starSp:removeFromParentAndCleanup(true)
            starSp = nil
        end
        if mStar < s then
            starPic = "tactical_star2.png"
        else
            starPic = "tactical_star1.png"
        end
        starSp = CCSprite:createWithSpriteFrameName(starPic)
        starSp:setAnchorPoint(ccp(0.5,0.5))
        starSp:setPosition(ccp(posX,posY))
        starSp:setScale((iconSize-2)/starSp:getContentSize().width)
        posBg:addChild(starSp,5+s)
        posX = posX + iconSize
    end

	return posBg
end
--弹出战术组件主面板
--param layerNum: 面板的层
function tacticalVoApi:showMainDialog(layerNum,tabIndex,initUpType)
	local openFlag,needLv = self:isOpen()
	if openFlag == 1 then
		local function showDialog()
			require "luascript/script/game/scene/gamedialog/tactical/tacticalMainDialog"
			if tabIndex == nil then
				tabIndex = 0
			end
		    local td=tacticalMainDialog:new(tabIndex,initUpType)
		    local tbArr={getlocal("tactical_main_sub1"),getlocal("tactical_main_sub2"),getlocal("tactical_main_sub3")}
			local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("tactical_title"),true,layerNum)
			sceneGame:addChild(dialog,layerNum)
		end
	    -- if self.initFlag == false then
			self:initData(showDialog)
		-- else
		-- 	showDialog()
		-- end
	elseif openFlag == 2 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tactical_lvNotEnought",{needLv}),30)
	end
end

--upType 提升类型（1 升级 2 升星）
function tacticalVoApi:showDetailDialog(layerNum,tPos,upType)
	require "luascript/script/game/scene/gamedialog/tactical/tacticalSDialog"

    local sd=tacticalSDialog:new(tPos,upType)
    local dialog= sd:init(layerNum)
end

--打开组件位升星or升阶成功小面板 lastData 升级或升星前的状态数据
function tacticalVoApi:showTacticalUpDialog(layerNum,tPos,upType,callBack,lastData)
	require "luascript/script/game/scene/gamedialog/tactical/tacticalUpSDialog"

    local sd=tacticalUpSDialog:new(tPos,upType,callBack,lastData)
    local dialog= sd:init(layerNum)
end

--打开分享的芯片小面板
function tacticalVoApi:showShareChipDetailDialog(layerNum,chipId)
	require "luascript/script/game/scene/gamedialog/tactical/tacticalChipSDialog"
    local sd=tacticalChipSDialog:new(nil,nil,chipId)
    local dialog= sd:init(layerNum)
end

--打开自己的芯片小面板
function tacticalVoApi:showChipDetailDialog(layerNum,tPos,cIndex)
	require "luascript/script/game/scene/gamedialog/tactical/tacticalChipSDialog"
    local sd=tacticalChipSDialog:new(tPos,cIndex)
    local dialog= sd:init(layerNum)
end

--打开芯片进化小面板
function tacticalVoApi:showChipUpDialog(layerNum,tPos,cIndex,doCallBack)
	require "luascript/script/game/scene/gamedialog/tactical/tacticalChipUpSDialog"
    local sd=tacticalChipUpSDialog:new(tPos,cIndex)
    local dialog= sd:init(layerNum,doCallBack)
end

--打开同阶效果小面板
function tacticalVoApi:showEffectSDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/tactical/tacticalEffectSDialog"
    local sd=tacticalEffectSDialog:new()
    local dialog= sd:init(layerNum)
end


--打开芯片碎片详情面板
function tacticalVoApi:showFragmentSDialog(layerNum,fragmentId,doCallBack,btnStr)
	require "luascript/script/game/scene/gamedialog/tactical/tacticalFragSDialog"
    local sd=tacticalFragSDialog:new()
    local dialog= sd:init(layerNum,fragmentId,doCallBack,btnStr)
end

--弹出芯片碎片分解面板
--param layerNum: 显示层次
--param fragmentId: 芯片碎片配置id
--param doCallBack: 分解后的回调
function tacticalVoApi:showDecomposeDialog(layerNum,fragmentId,doCallBack)
	require "luascript/script/game/scene/gamedialog/tactical/tacticalFragDeSDialog"
	local smallDialog=tacticalFragDeSDialog:new()
	smallDialog:init(layerNum,fragmentId,doCallBack)
	return smallDialog
end

function tacticalVoApi:setAutoDecomposeData(costFragmentId,moreNum)
	self.autoSellFragmentId = costFragmentId
	self.autoMoreNum = moreNum
end

function tacticalVoApi:getAutoDecomposeData()
	return self.autoSellFragmentId,self.autoMoreNum
end

--弹出芯片碎片自动分解面板
--param layerNum: 显示层次
--param autoGet: 自动分解可得道具
--param doCallBack: 分解后的回调
function tacticalVoApi:showAutoDecomposeDialog(layerNum,autoGet,doCallBack)
	require "luascript/script/game/scene/gamedialog/tactical/tacticalFragAutoDeSDialog"
	local smallDialog=tacticalFragAutoDeSDialog:new()
	smallDialog:init(layerNum,autoGet,doCallBack)
	return smallDialog
end


function tacticalVoApi:showUpStarSuccess(tPos,chipIdTb,layerNum,afterCallBack)
    local layer = CCLayer:create()
    sceneGame:addChild(layer,layerNum)
    self.rewardLayer = layer

    local function callback()
     
    end
    local sceneSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),callback)
    sceneSp:setContentSize(G_VisibleSize)
    sceneSp:setAnchorPoint(ccp(0,0))
    sceneSp:setPosition(ccp(0,0))
    sceneSp:setTouchPriority(-(layerNum)*20-1)
    layer:addChild(sceneSp,1)

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/optimize/storyOptimizeImage.plist")
    local function showReward()
        local mIcon
        if tPos then
	        mIcon = self:getTacticalIconByPos(tPos)
	    elseif chipIdTb then
	    	mIcon = self:getChipIconById(chipIdTb[1],1)
	    end
        if mIcon then
            local function callback3()
                local lightSp1 = CCSprite:createWithSpriteFrameName("story_passLight1.png")
                lightSp1:setAnchorPoint(ccp(0.5,0.5))
                lightSp1:setPosition(ccp(320+7,G_VisibleSizeHeight/2+100))
                layer:addChild(lightSp1,2)

                local lightSp2 = CCSprite:createWithSpriteFrameName("story_passLight2.png")
                lightSp2:setAnchorPoint(ccp(0.5,0.5))
                lightSp2:setPosition(ccp(320+7,G_VisibleSizeHeight/2+100))
                layer:addChild(lightSp2,3)

                local particleS = CCParticleSystemQuad:create("public/optimize/story_pass.plist")
                particleS:setScale(1.5)
                particleS:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
                layer:addChild(particleS,4)

                local rotate = CCRotateBy:create(3,360)
                local repeatForever1 = CCRepeatForever:create(rotate)
                local reverseBy1 = rotate:reverse()
                local repeatForever2 = CCRepeatForever:create(reverseBy1)

                lightSp1:runAction(repeatForever1)
                lightSp2:runAction(repeatForever2)
                
                local descBg = CCSprite:createWithSpriteFrameName("tactical_get_title.png")
                descBg:setPosition(ccp(320,G_VisibleSizeHeight/2+300))
                layer:addChild(descBg,6)

                local titleStr = 1
                if tPos then
                	titleStr = getlocal("tactical_upStar_success")
                else
                	local upFlag = chipIdTb[2]
                	if upFlag == 1 then
                		titleStr = getlocal("tactical_do1_success")
                	else
                		titleStr = getlocal("tactical_do2_success")
                	end
                end
                local lb=GetTTFLabelWrap(titleStr,G_t23,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                lb:setAnchorPoint(ccp(0.5,0))
                descBg:addChild(lb)
                lb:setPosition(ccp(descBg:getContentSize().width/2,10))
                if tPos then
	                local getContentBg = CCSprite:createWithSpriteFrameName("optimize_blackAlphaBar.png")
	                getContentBg:setPosition(ccp(320,G_VisibleSizeHeight/2-100))
	                layer:addChild(getContentBg,7)
	                --星级
	                local iconSize = 60
	                local maxNum = self:getMaxStar()
	                local tVo = self:getTacticalVoByPos(tPos)
	                local curStar = 0
	                if tVo then
	                    curStar = tVo:getStar()
	                end
	                local function playStarAc(acPosx,acPosy)
		                if acPosx and acPosy then
			                local starAcSp=CCSprite:createWithSpriteFrameName("tacUpStar_1.png")
			                starAcSp:setAnchorPoint(ccp(0.5,0.5))
			                starAcSp:setPosition(ccp(acPosx,acPosy))
			                getContentBg:addChild(starAcSp)
			                local blendFunc=ccBlendFunc:new()
					        blendFunc.src=GL_SRC_ALPHA
					        blendFunc.dst=GL_ONE
					        starAcSp:setBlendFunc(blendFunc)
			                
			                local pzArr=CCArray:create()
			                for kk=1,10 do
			                    local nameStr="tacUpStar_"..kk..".png"
			                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
			                    if frame then
			                        pzArr:addObject(frame)
			                    end
			                end
			                local animation=CCAnimation:createWithSpriteFrames(pzArr)
			                animation:setDelayPerUnit(0.07)
			                local animate=CCAnimate:create(animation)

			                local function removeStarAcSp()
			                	starAcSp:stopAllActions()
			                	starAcSp:removeFromParentAndCleanup(true)
			                	starAcSp = nil
			                end
			                local removeFun = CCCallFuncN:create(removeStarAcSp)

							local acArr = CCArray:create()
							acArr:addObject(animate)
							acArr:addObject(removeFun)

							local seq = CCSequence:create(acArr)
			                starAcSp:runAction(seq)
			            end
	                end
	                local posX,posY = (getContentBg:getContentSize().width - iconSize * maxNum)/2 + iconSize/2,getContentBg:getContentSize().height/2
	                for s=1,maxNum do
	                	local starPic
	                    if curStar < s then
	                        starPic = "tactical_star2.png"
	                    else
	                        starPic = "tactical_star1.png"
	                    end
	                    local starSp = CCSprite:createWithSpriteFrameName(starPic)
	                    starSp:setAnchorPoint(ccp(0.5,0.5))
	                    starSp:setPosition(ccp(posX,posY))
	                    getContentBg:addChild(starSp)
	                    if curStar == s then
	                    	starSp:setRotation(65)
			                starSp:setOpacity(20)
			                starSp:setScale(8)
                            
                            local rotate=CCRotateTo:create(0.13, 0)
			                local fadeto=CCFadeTo:create(0.13,255)
			                local scaleTo=CCScaleTo:create(0.13,0.78)

			                local acArr=CCArray:create()
							acArr:addObject(rotate)
							acArr:addObject(fadeto)
							acArr:addObject(scaleTo)

							local seq=CCSpawn:create(acArr)

							local scaleTo2=CCScaleTo:create(0.07,1)

							local function playStarAction()
			                	starSp:stopAllActions()
			                	playStarAc(starSp:getPositionX(),starSp:getPositionY())
			                end
			                local acFun = CCCallFuncN:create(playStarAction)

			                local acArr2 = CCArray:create()
							acArr2:addObject(seq)
							acArr2:addObject(scaleTo2)
							acArr2:addObject(acFun)

							local seq2 = CCSequence:create(acArr2)
							starSp:runAction(seq2)
	                    end
	                    posX = posX + iconSize
	                end
	            end

                local function stayChapter( ... )
                    self:removeRewardLayer()
                    if afterCallBack then
                        afterCallBack()
                    end
                end

                local leftItem=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",stayChapter,nil,getlocal("confirm"),25,nil,8)
                local theMenu = CCMenu:createWithItem(leftItem)
                theMenu:setTouchPriority(-(layerNum)*20-2)
                theMenu:setAnchorPoint(ccp(1,0.5))
                theMenu:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2-200))
                layer:addChild(theMenu,8)
            end
            mIcon:setScale(0)
            mIcon:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+100))
            layer:addChild(mIcon,5)
            local ccScaleTo = CCScaleTo:create(0.6,150/mIcon:getContentSize().width)
            local ccScaleTo1 = CCScaleTo:create(0.1,(150+100)/mIcon:getContentSize().width)
            local ccScaleTo2 = CCScaleTo:create(0.1,150/mIcon:getContentSize().width)
            local callFunc3=CCCallFunc:create(callback3)
            local acArr=CCArray:create()
            acArr:addObject(ccScaleTo)
            acArr:addObject(ccScaleTo1)
            acArr:addObject(ccScaleTo2)
            acArr:addObject(callFunc3)
            local seq=CCSequence:create(acArr)
            mIcon:runAction(seq)
        end
    end

    local callFunc=CCCallFunc:create(showReward)
    local delay=CCDelayTime:create(0.2)
    local acArr=CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    sceneSp:runAction(seq)
end

function tacticalVoApi:removeRewardLayer()
    if self.rewardLayer then
        self.rewardLayer:removeAllChildrenWithCleanup(true)
        self.rewardLayer:removeFromParentAndCleanup(true)
        self.rewardLayer = nil
    end
end

--抽资源
--type 获取消耗稀土还是钻石   num 是抽1次 还是5次
function tacticalVoApi:lotteryResources(ltype,num,cost,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.items then
				if base.harmonyversion == 1 and sData.data.hReward then
					local hReward = FormatItem(sData.data.hReward[1])[1]
					G_addPlayerAward(hReward.type,hReward.key,hReward.id,hReward.num)
				end
				if ltype==1 then
					playerVoApi:setGems(playerVoApi:getGems() - cost)
				elseif ltype==2 then
				    playerVoApi:setGold(playerVoApi:getGold() - cost)
				end

                if callback then
                	local award = {}
					for k,v in pairs(sData.data.items) do
						if v and v[1] and v[2] then
							local newTb = {}
							newTb[v[1]]=v[2]
							table.insert(award,newTb)
		                end
	                end
					local reward=FormatItem({tac=award})

                	callback(reward)
                end
			end

			if base.playIntegrateSwitch == 1 then
				eventDispatcher:dispatchEvent("playIntegrate.resetIcon")
			end
		end
	end
	local cmd
	if ltype==1 then--金币抽奖
		cmd="component.set.gLotteryDraw"
	elseif ltype==2 then--资源抽奖
		cmd="component.set.rLotteryDraw"
	end
	if cmd then
		socketHelper:tacticalLottery(cmd,num,cost,onRequestEnd)
	end
end

--升级组件位
function tacticalVoApi:upgradeLevel(callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if callback then
				callback()
			end
		end
	end
	socketHelper:tacticalUpgradeLevel(onRequestEnd)
end

--升星升阶组件位  upStar 是否是升星 true 升星， false 升阶
function tacticalVoApi:upgradeStar(tPos,upStar,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if callback then
				callback()
			end
		end
	end
	if upStar == true then
		socketHelper:tacticalUpgradeStar(tPos,onRequestEnd)
	else
		socketHelper:tacticalUpgradeRank(tPos,onRequestEnd)
	end
end


--芯片激活
function tacticalVoApi:chipUnlock(tPos,chipIndex,callback)
    local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			-- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tactical_do1_success"),30)
			if callback then
				callback()
			end
		end
	end
	socketHelper:tacticalUnlockChip(tPos,chipIndex,onRequestEnd)
end

--芯片进阶
function tacticalVoApi:chipUp(tPos,chipIndex,callback)
    local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			-- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tactical_do2_success"),30)
			if callback then
				callback()
			end
		end
	end
	socketHelper:tacticalUpChip(tPos,chipIndex,onRequestEnd)
end

--分解芯片碎片 fId 碎片id
function tacticalVoApi:sellChipFragment(fId,num,callback)
    local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
            if sData and sData.data and sData.data.reward then
            	local sellGet = {tac=sData.data.reward}
				G_showRewardTip(FormatItem(sellGet),true)
		    end

			if callback then
				callback()
			end
		end
	end
	socketHelper:tacticalSellChip(fId,num,onRequestEnd)
end


------------------------探宝相关---------------------------
--获得每天的探宝次数
function tacticalVoApi:getLotteryTimesEveryDay()
	-- b87 探宝次数增加
    local timesBuff = G_addBuff("b87") or 0
    return tonumber(comShopCfg.taskNum) + timesBuff
end
--获得探宝时长(配置，单位s)
function tacticalVoApi:getLotteryTime()
	return comShopCfg.totalTime
end

--获得每次结算时长(配置，单位s)
function tacticalVoApi:getSettleTime()
	return comShopCfg.settleTime
end

--获得每次结算次数(配置，单位s)
function tacticalVoApi:getSettleNum()
	return comShopCfg.settleNum
end


--每天的协助探宝次数
function tacticalVoApi:getHelpTimesEveryDay()
   return tonumber(comShopCfg.helpLimit)
end

--每次同时存在的协助探宝队列数量
function tacticalVoApi:getHelpTeamNumOneTime()
   return tonumber(comShopCfg.helpOnce)
end

--一次探宝可被协助的队列数量
function tacticalVoApi:getHelpPlaceCfg()
	return tonumber(comShopCfg.helpPlace)
end

function tacticalVoApi:getAcPointReNumCfg()
	return SizeOfTable(comShopCfg.giftNeed)
end

function tacticalVoApi:getAcPointCfgByIndex(index)
	if index and comShopCfg.giftNeed[index] then
		return comShopCfg.giftNeed[index]
	end
	return nil
end

function tacticalVoApi:getMaxAcPoint()
	return self:getAcPointCfgByIndex(self:getAcPointReNumCfg())
end

function tacticalVoApi:getAcPointRewardCfgByIndex(index)
	if index and comShopCfg.stepGift[index] then
		return comShopCfg.stepGift[index].r
	end
	return nil
end

--刷新任务花费
function tacticalVoApi:lotteryRefreshCost()
	return comShopCfg.refreshCost
end

--基础奖励
function tacticalVoApi:getLotteryBaseReward()
	local rdTb=FormatItem(comShopCfg.baseGift)
	return rdTb
end

--行动点
function tacticalVoApi:getLotteryAcPointReward()
	return FormatItem(comShopCfg.processAdd)
end

--额外奖励
function tacticalVoApi:getLotteryExtraReward()
	return FormatItem(comShopCfg.extraPool)
end


--协助奖励
function tacticalVoApi:getHelpReward()
	return FormatItem(comShopCfg.helpGift)
end

function tacticalVoApi:getPerfectShipStr(perfectId)
	local perfectCfg = comShopCfg.perfectList[perfectId]
	if perfectCfg then
		local nameStr = ""
		if perfectCfg.shipLevel then
           nameStr = getlocal("tacLottery_shipLv_min",{getlocal("serverCompetition_ship_color_"..G_shipColorMap[perfectCfg.shipLevel])})
		end

		if perfectCfg.shipType then
           if perfectCfg.shipType==1 then
		        nameStr=nameStr..getlocal("tanke")
		    elseif perfectCfg.shipType==2 then
		        nameStr=nameStr..getlocal("jianjiche")
		    elseif perfectCfg.shipType==4 then
		        nameStr=nameStr..getlocal("zixinghuopao")
		    elseif perfectCfg.shipType==8 then
				nameStr=nameStr..getlocal("huojianche")
			end
		else
			nameStr=getlocal("tacLottery_shipType_any")..nameStr
	    end

		
		return nameStr
	end
	return ""
end

function tacticalVoApi:getTaskQualityColor(qualityId)
	-- 白、绿、蓝、紫、橙、红；
	if qualityId==2 then
        return G_PropertyColor18
    elseif qualityId==3 then
        return G_PropertyColor19
    elseif qualityId==4 then
        return G_PropertyColor20
    elseif qualityId==5 then
        return G_PropertyColor21
    elseif qualityId==6 then
        return G_PropertyColor22
    end
    return G_ColorWhite
end

--获得探索任务的品质
function tacticalVoApi:getTaskQualityByTankNum(tNum)
	local quality = 1
	for i=1,SizeOfTable(comShopCfg.numNeed) do
		if tNum <= comShopCfg.numNeed[i][2] and tNum >= comShopCfg.numNeed[i][1] then
			quality = i
			break
		end
	end
	return quality
end

--品质加成
function tacticalVoApi:getQualityAdd(quality)
	if quality > 0 and quality <= SizeOfTable(comShopCfg.numUp) then
		return comShopCfg.numUp[quality]
	end
	return 0
end

function tacticalVoApi:getHelpRewardUp()
	return comShopCfg.helpUp
end

function tacticalVoApi:getHelpNeedTroopNum()
	return comShopCfg.helpRate
end

function tacticalVoApi:getDoubleItemNums()
	return SizeOfTable(comShopCfg.doubleItem)
end

function tacticalVoApi:getDoubleItemByIndex(doubleIndex)
	if doubleIndex and doubleIndex > 0 and doubleIndex <= SizeOfTable(comShopCfg.doubleItem) then
		return comShopCfg.doubleItem[doubleIndex]
	end
	return nil
end

function tacticalVoApi:getDoubleCost(doubleIndex)
	local itemId = self:getDoubleItemByIndex(doubleIndex)
	if itemId and propCfg[itemId] then
		return tonumber(propCfg[itemId].gemCost)
	end
	return nil
end

function tacticalVoApi:initLotteryData(lotteryData)
	if lotteryData then
		----自己的探宝信息
		if lotteryData.task then--未开始探宝的任务信息{taskId,tId,tNum,}
			self.taskInfo = lotteryData.task
		end
       
		if lotteryData.rwd then--未领取的任务奖励 只保留三天的 里面是{{},{},...}
			self.lotteryRewardTb = {}
			require "luascript/script/game/gamemodel/tactical/tacLotteryRewardVo" 
			for k,v in pairs(lotteryData.rwd) do
				if v then
					local rewardVo = tacLotteryRewardVo:new()
					rewardVo:initWithData(k,v)
					table.insert(self.lotteryRewardTb,rewardVo)
				end
			end
		end

		if lotteryData.dn then--今日已消耗任务次数
			self.lotteryTimes = lotteryData.dn
		end

		if lotteryData.rtime then--当日0点时间戳（重置任务次数和协助任务次数）
			self.lotteryResetTs = lotteryData.rtime + 86400
		end

		if lotteryData.extask then--当前探宝的信息{任务ID,执行任务的部队id,部队数量,开始时间戳st,结束时间戳et}
			require "luascript/script/game/gamemodel/tactical/tacLotteryMyInfoVo"
			self.lotteryInfo = tacLotteryMyInfoVo:new() 
			self.lotteryInfo:initWithData(lotteryData.extask)
		end

		if lotteryData.rlog then--当前任务已发放阶段奖励记录 1 已发放
			self.lotReLog = lotteryData.rlog
		end

		if lotteryData.helper then--当前探宝时的协助探宝者信息
			-- 3003176,//id
		   --      "阿里伯特缪尔",//昵称
		   --      201,//头像
		   --      "a20155",//船
		   --      525//船数量
			self.lotteryHelperTb = lotteryData.helper
		end
        
        ----协助别人探宝信息
        if lotteryData.xrwd then--协助别人 获得的奖励（未领取的）只保留三天的 里面是{{},{},...}
        	self.helpedReward = {}
			require "luascript/script/game/gamemodel/tactical/tacLotteryHelpRewardVo" 
			for k,v in pairs(lotteryData.xrwd) do
				if v then
					local rewardVo = tacLotteryHelpRewardVo:new()
					rewardVo:initWithData(k,v)
					table.insert(self.helpedReward,rewardVo)
				end
			end
        end

		if lotteryData.help then--协助其他玩家任务数据 {{},{},...}
			self.helpLotteryTb = {}
			require "luascript/script/game/gamemodel/tactical/tacLotteryHelpSbVo" 
			for k,v in pairs(lotteryData.help) do
				if v then
					local helpVo = tacLotteryHelpSbVo:new()
					helpVo:initWithData(v)
					table.insert(self.helpLotteryTb,helpVo)
				end
			end
	    end

	    if lotteryData.xn then--今日可协助任务次数
	    	self.helpLotteryTimes = lotteryData.xn
	    end
		----玩家行动点信息
		if lotteryData.tac_point then--行动点数量
			self.acPoint = lotteryData.tac_point
		end
		if lotteryData.tacrwdlog then--行动点兑换奖励信息{1,0,1} 1 已领取  0 未领取
			self.acReward = lotteryData.tacrwdlog
		end
		eventDispatcher:dispatchEvent("tactical.lottery.refresh")
	end
end

function tacticalVoApi:getLotteryTaskInfo()
	return self.taskInfo
end

function tacticalVoApi:getTaskRewardUpTable(selectedTid,helpNum,taskInfo)
	local task = self.taskInfo
	if taskInfo then
		task = taskInfo
	end
	if task then
		local perfectId = task[1]
		local tNum = task[2]
		
		--任务品质
	    local taskQuality = self:getTaskQualityByTankNum(tNum)
	    local baseNum = comShopCfg.numNeed[taskQuality][1]--该品质任务所需最少船只
		local qualityUp = self:getQualityAdd(taskQuality)

        local perfectUp = 0
		if selectedTid then
			selectedTid = tonumber(selectedTid) or tonumber(RemoveFirstChar(selectedTid))
			local perfectCfg = comShopCfg.perfectList[perfectId]
			if perfectCfg then
				local isPerfect = true--是否加成完美收益
				if perfectCfg.shipType and perfectCfg.shipType ~= tonumber(tankCfg[tonumber(selectedTid)].type) then
					isPerfect = false
				end

				if perfectCfg.shipLevel and perfectCfg.shipLevel > tonumber(tankCfg[tonumber(selectedTid)].level) then
					isPerfect = false
				end
				if isPerfect == true then
					perfectUp = qualityUp * perfectCfg.rate
				end
			end
		end
		--{基础，完美，协助}
		local jcNum=qualityUp + (tNum - baseNum) * comShopCfg.extraUp
		return {jcNum, perfectUp, self:getHelpRewardUp() * helpNum}
    end
    return {0,0,0}
end

--任务的奖励收益加成
function tacticalVoApi:getTaskRewardUp(selectedTid,helpNum,taskInfo)
	local upTb = self:getTaskRewardUpTable(selectedTid,helpNum,taskInfo)
	local upValue = 0
	for k,v in pairs(upTb) do
		if v then
			upValue = upValue + v
		end
	end
	return upValue
end

function tacticalVoApi:checkIfResetNum()
	if self.lotteryResetTs and base.serverTime >= self.lotteryResetTs then
		self.lotteryTimes = 0
		self.helpLotteryTimes = self:getHelpTimesEveryDay()
		self.lotteryResetTs = self.lotteryResetTs + 86400
	end
end

--获取当前正在探宝的任务id，可用来判断当前是否正在探宝
function tacticalVoApi:getLotteryInfo()
	if self.lotteryInfo and self.lotteryInfo:IsExpired() == false then
		return self.lotteryInfo
	end
	return nil
end

--协助我探宝的玩家数量
function tacticalVoApi:getLotteryHelperNum()
	if self.lotteryHelperTb then
		local num = 0
		for k,v in pairs(self.lotteryHelperTb) do
			if v then
				num = num + 1
			end
		end
		return num
	end
	return 0
end
--协助我的玩家信息
function tacticalVoApi:getLotteryHelperByIndex(helpIndex)
    if self.lotteryHelperTb and self.lotteryHelperTb[helpIndex] then
		return self.lotteryHelperTb[helpIndex]
	end
	return nil
end

--获得当天的探宝次数(根据上一次的探宝时间以及探宝次数)
function tacticalVoApi:getCanLotteryTimesToday()
	self:checkIfResetNum()
	return tacticalVoApi:getLotteryTimesEveryDay() - (self.lotteryTimes or 0)
end

function tacticalVoApi:getHelpLotteryTb()
	return self.helpLotteryTb
end

function tacticalVoApi:getHelpLotteryTbSize()
	if self.helpLotteryTb then
		return SizeOfTable(self.helpLotteryTb)
	end
	return 0
end

--我协助的探宝信息
function tacticalVoApi:getHelpLotteryByIndex(helpIndex)
	if self.helpLotteryTb and self.helpLotteryTb[helpIndex] then
		return self.helpLotteryTb[helpIndex]
	end
	return nil
end


--当日可协助探宝次数
function tacticalVoApi:getCanHelpTimesToday()
	self:checkIfResetNum()
	if self.helpLotteryTimes then
		return self.helpLotteryTimes
	end
	return 0
end

function tacticalVoApi:getAcPoint()
	if self.acPoint then
		return self.acPoint
	end
	return 0
end

function tacticalVoApi:acPointIsReward(reIndex)
	if self.acReward and self.acReward[reIndex] and self.acReward[reIndex] == 1 then
		return true
	end
	return false
end

-- 获取可以选择的舰船
-- showLevel:筛选舰船等级
function tacticalVoApi:getCanSelectShips(minShipLevel)
	local allShips = G_clone(tankVoApi:getAllTanks())
	
    local tankTb = {}

	local tab={}
    local num=0;

    for k,v in pairs(allShips) do
        
        if #tankTb~=0 then
            num=v[1];
            for i,j in pairs(tankTb) do
                if j[1]==k then
                    num=num-j[2]
                end
            end
            if num~=0 then
                tab[k]={num}
            end
        else
            tab[k]=v
        end
    end

	local keyTb={}
    local keyTb2={}
    for k,v in pairs(tab) do
        table.insert(keyTb,{key=k})
    end
    local bcfg=buildingCfg[6]
    local proSid=Split(bcfg.buildPropSids,",")
    local resultType={}
    for kk=1,#proSid do
        if kk%2==0 then
            table.insert(resultType,tonumber(proSid[kk]))
        end
    end
    for kk=1,#playerCfg.addedTanks do
        table.insert(resultType,tonumber(playerCfg.addedTanks[kk]))
    end

    if minShipLevel==nil then
    	minShipLevel = comShopCfg.minShipLevel
    end
    for kk=#resultType,1,-1 do
        
        for k,v in pairs(keyTb) do
            if tonumber(resultType[kk])==v.key and tab[v.key][1]>0 and tankCfg[v.key].level>=minShipLevel then
                local sortId=tonumber(tankCfg[v.key].sortId)
                table.insert(keyTb2,{v,sortId})
            end
        end
    end

    --按sortId排序
    local sortTb=function(a,b)
        return a[2]>b[2]
    end
    table.sort(keyTb2,sortTb)
    local tempTb={}
    for k,v in pairs(keyTb2) do
        table.insert(tempTb,v[1])
    end


    return tempTb,tab
end

--自动选择探宝/协助探宝的部队
function tacticalVoApi:getBestShipForLottery(perfectId,shipNum)
	
	
	local tempTb,tab = self:getCanSelectShips()

    if perfectId then
	    local perfectCfg = comShopCfg.perfectList[perfectId]
	    if perfectCfg then
		    for k,v in pairs(tempTb) do
		    	if tab and tab[v.key] and tab[v.key][1] >= shipNum then
				    local isPerfect = false--是否加成完美收益
					if perfectCfg.shipType and perfectCfg.shipType ~= tonumber(tankCfg[v.key].type) then
						isPerfect = false
					end
					
					if perfectCfg.shipLevel and perfectCfg.shipLevel > tonumber(tankCfg[v.key].level) then
						isPerfect = false
					end
					if isPerfect == true then
						return v.key
					end
				end
			end
		end
	end

	for k,v in pairs(tempTb) do
    	if tab and tab[v.key] and tab[v.key][1] >= shipNum then
    		return v.key
		end
	end
	return nil
end

--是否可以发送邀请信息到军团聊天界面
function tacticalVoApi:checkIfCanSendRequest()
	if self.sendChatTs == nil then
	    return true
	end
	if base.serverTime > self.sendChatTs + 60 then
	    return true
	end
    return false
end

function tacticalVoApi:resetSendChatTs()
	self.sendChatTs = base.serverTime
end


function tacticalVoApi:getLotteryRewardTbSize()
	if self.lotteryRewardTb then
		local realTb = {}
		local isChanged = false--是否有奖励过期
		local rewardInfo
	    for i=1,SizeOfTable(self.lotteryRewardTb) do
	    	rewardInfo = self.lotteryRewardTb[i]
			if rewardInfo and rewardInfo:IsExpired() == false then
			    table.insert(realTb,rewardInfo)
		    else
		    	isChanged = true
			end
		end
		if isChanged == true then
			self.lotteryRewardTb = realTb
		end
		return SizeOfTable(realTb)
	end
	return 0
end

function tacticalVoApi:getLotteryRewardByIndex(index)
	if self.lotteryRewardTb then
		return self.lotteryRewardTb[index]
	end
	return nil
end

function tacticalVoApi:getLotteryHelpRewardTbSize()
	if self.helpedReward then
		local realTb = {}
		local isChanged = false--是否有奖励过期
		local rewardInfo
	    for i=1,SizeOfTable(self.helpedReward) do
	    	rewardInfo = self.helpedReward[i]
			if rewardInfo and rewardInfo:IsExpired() == false then
			    table.insert(realTb,rewardInfo)
		    else
		    	isChanged = true
			end
		end
		if isChanged == true then
			self.helpedReward = realTb
		end
		return SizeOfTable(realTb)
	end
	return 0
end

function tacticalVoApi:getLotteryHelpRewardByIndex(index)
	if self.helpedReward then
		return self.helpedReward[index]
	end
	return nil
end


--弹出战术组件探宝主面板
--param layerNum: 面板的层
function tacticalVoApi:showLotteryDialog(layerNum)
	local openFlag,needLv = self:isOpen()
	if openFlag == 1 then
		local function showDialog()
			require "luascript/script/game/scene/gamedialog/tactical/tacLotteryDialog"
		    local td=tacLotteryDialog:new()
		    local tbArr={}
			local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("tacLottery_title"),true,layerNum)
			sceneGame:addChild(dialog,layerNum)
		end
		self:getLotteryData(showDialog)
	elseif openFlag == 2 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tactical_lvNotEnought",{needLv}),30)
	end
end


--打开探宝详情的小面板
function tacticalVoApi:showLotterySDialog(layerNum,parentDialog,showLotteryInfo)
	require "luascript/script/game/scene/gamedialog/tactical/tacLotterySDialog"
    local sd=tacLotterySDialog:new()
    local dialog= sd:init(layerNum,parentDialog,showLotteryInfo)
    return sd
end


--协助探宝详情的小面板
function tacticalVoApi:showLotteryHelpSDialogByInfo(lotteryInfo,parentDialog,layerNum)
	require "luascript/script/game/scene/gamedialog/tactical/tacLotteryHelpSDialog"
    local sd=tacLotteryHelpSDialog:new()
    local dialog= sd:init(lotteryInfo,parentDialog,layerNum)
end

--协助探宝详情的小面板
function tacticalVoApi:showLotteryHelpSDialog(taskId,parentDialog,layerNum)
	local function showHelpInfo(lotteryInfo)
		require "luascript/script/game/scene/gamedialog/tactical/tacLotteryHelpSDialog"
	    local sd=tacLotteryHelpSDialog:new()
	    local dialog= sd:init(lotteryInfo,parentDialog,layerNum)
	end
	self:getUserLotteryInfo(taskId,showHelpInfo)
end

-- 布阵选择舰队小面板
function tacticalVoApi:showSelectFleetSmallDialog(selectedTid,tNum,layerNum,callback,isPeakArena)
	require "luascript/script/game/scene/gamedialog/tactical/tacLotterySelectFleetSDialog"
	local td=tacLotterySelectFleetSDialog:new()
	td:init(selectedTid,tNum,layerNum,callback,isPeakArena)
end

--探宝奖励预览
function tacticalVoApi:showLotteryRewardViewSDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/tactical/tacLotteryRewardViewSDialog"
    local sd=tacLotteryRewardViewSDialog:new()
    local dialog= sd:init(layerNum)
end

--探宝领奖
function tacticalVoApi:showLotteryRewardSDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/tactical/tacLotteryRewardSDialog"
    local sd=tacLotteryRewardSDialog:new()
    local dialog= sd:init(layerNum)
end


--协助探宝领奖
function tacticalVoApi:showLotteryHelpRewardSDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/tactical/tacLotteryHelpRewardSDialog"
    local sd=tacLotteryHelpRewardSDialog:new()
    local dialog= sd:init(layerNum)
end

--打开探宝列表面板
function tacticalVoApi:showLotteryListDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/tactical/tacLotteryListDialog"
    local td=tacLotteryListDialog:new()
    local tbArr={}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("tacLottery_list"),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

--打开探宝事件面板
function tacticalVoApi:showLotteryEventDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/tactical/tacLotteryEventDialog"
    local td=tacLotteryEventDialog:new()
    local tbArr={}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("tacLottery_event"),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
end


--初始化数据
function tacticalVoApi:getLotteryData(callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
            if sData and sData.data and sData.data.treasure then
            	self:initLotteryData(sData.data.treasure)
		    end
			if callback then
				callback()
			end
		end
	end
	socketHelper:getTacticalLotteryData(onRequestEnd)
end


--开始探宝
function tacticalVoApi:startLottery(tId,callback)
    local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
            if sData and sData.data and sData.data.treasure then
            	self:initLotteryData(sData.data.treasure)
		    end
		    
			if callback then
				callback()
			end
            
            local info = tacticalVoApi:getLotteryInfo()
		    if info then
			    --任务品质
			    local taskQuality = info:getTaskQuality()
				local events={}
			    events["tacLottery_q"..taskQuality] = {type=1}
			    statisticsHelper:behaviorEvents(events)
			end
		end
	end
	socketHelper:tacticalStartLottery("a"..tId,onRequestEnd)
end

--终止探宝
function tacticalVoApi:endLottery(callback)
    local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
            if sData and sData.data and sData.data.treasure then
            	self:initLotteryData(sData.data.treasure)
		    end
			if callback then
				callback()
			end
		end
	end
	socketHelper:tacticalEndLottery(onRequestEnd)
end

--刷新探宝任务
function tacticalVoApi:refreshLotteryTask(callback)
    local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
            if sData and sData.data and sData.data.treasure then
            	self:initLotteryData(sData.data.treasure)
		    end

			if callback then
				callback()
			end
		end
	end
	socketHelper:tacticalRefreshLotteryTask(onRequestEnd)
	local events={}
    events["tacLottery_refresh"] = {type=1}
    statisticsHelper:behaviorEvents(events)
end


--获得探宝事件
function tacticalVoApi:getLotteryEvent(getPage,callback)
    local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
		if ret==true then
			local eventList = {}
			local page = getPage
			local hasMore = false
            if sData and sData.data then
                if sData.data.list then
                	require "luascript/script/game/gamemodel/tactical/tacLotteryEventVo"
	            	for k,v in pairs(sData.data.list) do
	            		if v then
	            			local eventVo = tacLotteryEventVo:new()
	            			eventVo:initWithData(v)
	            		    table.insert(eventList,eventVo)
	            		end
	            	end
	            end
	            if sData.data.page then
	            	page = sData.data.page
	            end
	            if sData.data.hasMore then
	            	hasMore = sData.data.hasMore
	            end
		    end

			if callback then
				callback(eventList,hasMore,page)
			end
		end
	end
	G_showLoginLoading()
	socketHelper:getTacticalLotteryEvent(getPage,onRequestEnd)
end

--获得探宝列表
function tacticalVoApi:getLotteryList(callback)
    local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
		if ret==true then
			local list = {}
            if sData and sData.data and sData.data.list then
            	require "luascript/script/game/gamemodel/tactical/tacLotteryUserInfoVo"
            	for k,v in pairs(sData.data.list) do
            		if v then
            			local userInfo = tacLotteryUserInfoVo:new()
            			userInfo:initWithData(v)
            		    table.insert(list,userInfo)
            		end
            	end
		    end

			if callback then
				callback(list)
			end
		end
	end
	G_showLoginLoading()
	socketHelper:getTacticalLotteryList(onRequestEnd)
end

--获得玩家探宝信息
function tacticalVoApi:getUserLotteryInfo(taskId,callback)
    local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			local returnData
            if sData and sData.data and sData.data.info then
            	require "luascript/script/game/gamemodel/tactical/tacLotteryUserInfoVo"
                returnData = tacLotteryUserInfoVo:new()
                returnData:initWithData(sData.data.info)
	        end
	        if callback then
				callback(returnData)
			end
		end
	end
	socketHelper:getTacticalLotteryInfo(taskId,onRequestEnd)
end

--协助某人探宝 tId 选择的船id
function tacticalVoApi:helpLottery(taskId,tId,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			--更新玩家探宝信息(help信息发生变化，部队数据发生变化)
		    if sData and sData.data and sData.data.treasure then
            	self:initLotteryData(sData.data.treasure)
		    end
		    --被协助者的信息（helper信息发生变化）
			if callback then
				callback(0)--返回结果0协助成功 1探宝已结束 2 协助队列已满 3 探宝者已不在该军团 4 当前玩家已不在该军团，如被踢
			end

			local events={}
		    events["tacLottery_help"] = {type=1}
		    statisticsHelper:behaviorEvents(events)
		else
			if callback then
				callback(-1)--返回结果0协助成功 -1协助失败
			end
		end
	end
	socketHelper:tacticalHelpLottery(taskId,"a"..tId,onRequestEnd)
end

--终止协助探宝
function tacticalVoApi:endHelpLottery(taskId,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
            if sData and sData.data and sData.data.treasure then
            	self:initLotteryData(sData.data.treasure)
		    end
			if callback then
				callback(0)--返回结果0终止协助成功 1探宝已结束 2 探宝已被终止如：探宝者已不在该军团 3 协助探宝被强制终止，如被踢
			end
		else
			if callback then
				callback(-1)
			end
		end
	end
	socketHelper:tacticalEndHelpLottery(taskId,onRequestEnd)
end


--领取探宝奖励
function tacticalVoApi:getLotteryReward(rewardIndex,doubleIndex,callback,layerNum)
	local param
	if rewardIndex == 0 then--全部领取
        param = 0
	else
		local rewardInfo = self:getLotteryRewardByIndex(rewardIndex)
		if rewardInfo ==  nil then
			do return end
		end
		if rewardInfo:IsExpired() == true then--已过期
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_reward_expired"),30)
			do return end
		end
		param = rewardInfo:getId()
	end
	local gemCost,propCost,buyNum = 0,0,0
	local itemId
	if doubleIndex and doubleIndex > 0 then
		itemId = self:getDoubleItemByIndex(doubleIndex)
		if itemId then
			local cost = self:getDoubleCost(doubleIndex)
			local itemNum=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(itemId)))
			if rewardIndex == 0 then
				local num = self:getLotteryRewardTbSize()
				if itemNum < num then
					propCost = itemNum
					buyNum = num - itemNum
				else
					propCost = num
				end
			else
				if itemNum > 0 then
					propCost = 1
				else
					buyNum = 1
				end
			end
			if buyNum > 0 then
				gemCost = buyNum * cost
			end
		end
	end
    local oldPoint = tacticalVoApi:getAcPoint()
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
            if sData and sData.data then
            	if propCost > 0 and itemId then
	            	local id=tonumber(RemoveFirstChar(itemId))
	                bagVoApi:useItemNumId(id,propCost)
	            end
	            if gemCost > 0 and playerVoApi:getGems() >= gemCost then
                    playerVoApi:setGems(playerVoApi:getGems()-gemCost)
	            end
            	if sData.data.treasure then
	            	self:initLotteryData(sData.data.treasure)
			    end
			    local getPoint = tacticalVoApi:getAcPoint() - oldPoint
                if sData.data.reward then
					local reward=FormatItem(sData.data.reward)
	                for k,v in pairs(reward) do
	                    G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num))
	                end
	                --后端没返回获得的行动点，前端需要展示
	                local addPoint = tacticalVoApi:getLotteryAcPointReward()
	                if getPoint > addPoint[1].num then
	                	addPoint[1].num = getPoint
	                end

					table.insert(reward,addPoint[1])

	                G_showRewardTip(reward,true)
	            end
		    end
			if callback then
				callback()
			end
		end
	end
	local function sendRequestFun()
	    if doubleIndex and doubleIndex > 0 then
		    local events={}
		    local num = 1
		    if rewardIndex == 0 then
		    	num = self:getLotteryRewardTbSize()
		    end
		    events["tacLottery_double"..doubleIndex] = {type=2,value=num}
		    statisticsHelper:behaviorEvents(events)
		end
		socketHelper:getTacticalReward(param,doubleIndex,onRequestEnd)
	end
	if gemCost > 0 then
		local function touchBuy()
			if gemCost>playerVoApi:getGems() then --金币不足
                GemsNotEnoughDialog(nil,nil,gemCost-playerVoApi:getGems(),layerNum+2,gemCost)
            else
            	sendRequestFun()
            end
		end
        local smallD=smallDialog:new()
        smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("activity_republicHui_notEnough",{gemCost,buyNum,getlocal(propCfg[itemId].name)}),nil,layerNum+1)
	else
		sendRequestFun()
	end
end

--领取协助探宝奖励
function tacticalVoApi:getLotteryHelpReward(rewardIndex,callback)
	local param
	if rewardIndex == 0 then--全部领取
        param = 0
	else
		local rewardInfo = self:getLotteryHelpRewardByIndex(rewardIndex)
		if rewardInfo ==  nil then
			do return end
		end
		if rewardInfo:IsExpired() == true then--已过期
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tacLottery_reward_expired"),30)
			do return end
		end
		param = rewardInfo:getId()
	end
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
            if sData and sData.data then
                if sData.data.treasure then
	            	self:initLotteryData(sData.data.treasure)
			    end
                if sData.data.reward then
					local reward=FormatItem(sData.data.reward)
	                for k,v in pairs(reward) do
	                    G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num))
	                end
	                G_showRewardTip(reward,true)
	            end
		    end
			if callback then
				callback()
			end
		end
	end
    socketHelper:getTacticalHelpReward(param,onRequestEnd)
end


--领取行动点奖励
function tacticalVoApi:getAcPointReward(reIndex,callback)
    local isReward=self:acPointIsReward(reIndex)
    local pointCost=self:getAcPointCfgByIndex(reIndex)
	if self:getAcPoint()>=pointCost and isReward==false then
		local function onRequestEnd(fn,data)
			local ret,sData=base:checkServerData(data)
			if ret==true then
	            if sData and sData.data then
	                if sData.data.reward then
	                	local reward=FormatItem(sData.data.reward)
		                for k,v in pairs(reward) do
		                    G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num))
		                end
		                G_showRewardTip(reward,true)
					end
					if sData.data.treasure then
		            	self:initLotteryData(sData.data.treasure)
				    end
			    end
				if callback then
					callback()
				end
			end
		end
	    socketHelper:getTacPointReward(reIndex,onRequestEnd)
	end
end

--获取增幅器图片
function tacticalVoApi:getZfqPic(id)
	return "zjtz_xp"..id..".png"
end

-- 显示拥有的属性总览信息
function tacticalVoApi:showZjtzSx(layerNum, sxTb, idx)
    require "luascript/script/game/scene/gamedialog/tactical/zjtzSxSD"
    local td = zjtzSxSD:new()
    local params = {layerNum = layerNum, titleStr = getlocal("zjtz_sx_title", {idx}), width = 530, height = 550, sxTb = sxTb}
    td:init(params)
end

-- 显示共振信息
function tacticalVoApi:showZjtzGz(layerNum)
    require "luascript/script/game/scene/gamedialog/tactical/zjtzGzSD"
    local td = zjtzGzSD:new()
    local params = {layerNum = layerNum, titleStr = getlocal("zjtz_gm"), width = 530, height = 666}
    td:init(params)
end

-- 显示转换
function tacticalVoApi:showZjtzZh(layerNum, refreshFun)
    require "luascript/script/game/scene/gamedialog/tactical/zjtzZhSD"
    local td = zjtzZhSD:new()
    local params = {layerNum = layerNum, titleStr = getlocal("zjtz_zz"), width = 530, height = 380, refreshFun=refreshFun}
    td:init(params)
end

-- 更换种类
function tacticalVoApi:showZjtzGh(layerNum, refreshFun, sIdx, oldIdx)
    require "luascript/script/game/scene/gamedialog/tactical/zjtzGhSD"
    local td = zjtzGhSD:new()
    local params = {layerNum = layerNum, titleStr = getlocal("zjtz_ghzl"), width = 580, height = 560, refreshFun=refreshFun, sIdx=sIdx, oldIdx=oldIdx}
    td:init(params)
end

-- 加装增幅器
function tacticalVoApi:showZjtzJz(layerNum, refreshFun, sIdx)
    require "luascript/script/game/scene/gamedialog/tactical/zjtzJZSD"
    local td = zjtzJZSD:new()
    local params = {layerNum = layerNum, titleStr = getlocal("zjtz_make_panel_title"), width = 580, height = 560, refreshFun=refreshFun, sIdx=sIdx}
    td:init(params)
end

-- 根据属性名获取每级增加值
function tacticalVoApi:getLvSxByLv(lv)
	-- 效果图跟配置不一致，策划说默认写死用第一个不改配置，策划说不会改了
    local cfg = componentUpCfg.Amplifiertype[1]
    local value = math.min(cfg.increase*100*lv, cfg.maxnum*100)
    return value.."%", value
    -- for k,v in pairs(cfgTb) do
    -- 	if nameStr == v.attribute then
    -- 		return math.min(v.initial + curLv*v.increase, v.maxnum)
    -- 	end
    -- end
end

-- 获取当前品质属性值
function tacticalVoApi:getLvSxByQuality(rankupIdx)
	local sxTb = componentUpCfg.rankup[rankupIdx]
	return  sxTb and sxTb.attribute or {}
end

-- 传奇品质（彩色）芯片是否开启
function tacticalVoApi:checkChipColor6IsOpen()
	return G_checkSwitchOpen("tacticalColor6")
end

function tacticalVoApi:checkChipColorIsMax(chipId)
	local bRet = false
	local cfg = self:getChipCfgById(chipId)
	local maxQuality = self:getMaxQuality()
	if cfg and cfg.color and cfg.color >= maxQuality then
		bRet = true
	end
	return bRet
end