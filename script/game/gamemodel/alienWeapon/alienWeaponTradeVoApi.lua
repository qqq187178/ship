-- 异星武器  贸易护航掠夺相关的voapi
alienWeaponTradeVoApi=
{	
	completeTaskNum = 0, -- 已经完成的护航任务数量
	refreshTaskNum = 0, -- 护航任务已经刷新次数

	leftRobNum = 0, -- 剩余掠夺数量
	buyRobNum = 0, -- 购买掠夺的次数
	refreshRobNum = 0, -- 掠夺玩家列表已经刷新次数
	lastRobUserId = nil, -- 上次掠夺的玩家id

	resetTime = nil, -- 重置时间戳，如果为空，则不需要重置

	tradeQueue = {}, -- 护航队列
	robQueue = {}, -- 当前可掠夺队列

	robQueueTime = nil, -- 抢夺略表过期时间
}  

function alienWeaponTradeVoApi:clear()

	self.completeTaskNum = 0
	self.refreshTaskNum = 0

	self.leftRobNum = 0
	self.buyRobNum = 0
	self.refreshRobNum = 0
	self.lastRobUserId = nil

	self.resetTime = nil

	self.tradeQueue = {}
	self.robQueue = {}

	self.robQueueTime = nil
end

function alienWeaponTradeVoApi:getTime()
	local time=alienWeaponTradingCfg.tradTime[1]
	--b56贸易护航速度提升x%：公式=（原时长）/（1+加速比例1+加速比例2+……+加速比例n），最终秒数向上取整
	local addNum=G_addBuff("b56") or 0
	time=time/(1+addNum)
	return time
end

-- 同步数据统一接口
function alienWeaponTradeVoApi:syncData(data)
	if data==nil then
		do return end
	end
	-- 护航相关数据
	local awData = data.alienweapon
	if awData then
		-- 贸易护航
		if awData.trade then
			self:initTradeData(awData.trade)
		end
		-- tinfo 基础数据
		if awData.tinfo then
			local tinfo = awData.tinfo
			-- 已经护航次数
			if tinfo.attacknum then
				self.completeTaskNum = tonumber(tinfo.attacknum)
			end 

			-- 已经刷新护航任务的次数
			if tinfo.lsnum then
				self.refreshTaskNum = tonumber(tinfo.lsnum)
			end

			-- 剩余掠夺次数
			if tinfo.robnum then
				self.leftRobNum = tonumber(tinfo.robnum[1])
				self.buyRobNum = tonumber(tinfo.robnum[2])
			end 

			-- 已经刷新掠夺列表的次数
			if tinfo.rlsnum then
				self.refreshRobNum = tonumber(tinfo.rlsnum)
			end

			-- 重置时间戳
			if tinfo.reset then
				self.resetTime = tonumber(tinfo.reset)
			end
		end
	end
	-- 掠夺列表相关数据
	local robData = data.roblist
	if robData and type(robData)=="table" then
		self:initRobData(robData)
	end
	-- 刷新日志未读数量
	if data.unread then
		alienWeaponRobReportVoApi:setUnreadNum(data.unread[1])
		alienWeaponTradeReportVoApi:setUnreadNum(data.unread[2])
	end
end

-- 是否需要重置数据
function alienWeaponTradeVoApi:checkResetData()
	-- 时间戳为空，则不需要拉数据
	if self.resetTime==nil then
		do return end
	end
	-- 是否为今天
	if G_isToday(self.resetTime)==false then
		self:requestTradeData()
	end
end

-------------------以下贸易护航相关-------------------
-- 初始化护航任务数据
function alienWeaponTradeVoApi:initTradeData(data)
	require "luascript/script/game/gamemodel/alienWeapon/alienWeaponTradeVo"
	self.tradeQueue={}
	for k,v in pairs(data) do
		-- 一个护航出征舰队
		local vo=alienWeaponTradeVo:new()
		v.id=k
		vo:initWithData(v)
		table.insert(self.tradeQueue,vo)
		-- 正在护航中的
		if alienWeaponTradeVoApi:getTradeState(v)~=0 then
			-- 更新舰队信息
			if v.troops then
				for kk,vv in pairs(v.troops) do
	                if vv and vv[1] and vv[2] then
	                    local id=(tonumber(vv[1]) or tonumber(RemoveFirstChar(vv[1])))
	                    local num=tonumber(vv[2])
	                    tankVoApi:setTanksByType(34+k,kk,id,num)
	                else
	                    tankVoApi:deleteTanksTbByType(34+k,kk)
	                end
	            end
			end
			-- 更新将领信息
			if v.hero then
				heroVoApi:setAlienWeaponHeroList(34+k,v.hero)
			end
			-- 更新超级装备信息
			if v.equip then
				superEquipVoApi:setBattleEquip(34+k,v.equip)
			end
			-- 更新超级装备信息
			if v.aitroops then
				AITroopsFleetVoApi:setAITroopsByType(34+k,v.aitroops)
			end

			-- 更新飞艇信息
			if v.airship then -- 这里没有需要的数据， 
				warAirShipTroopsVoApi:setAITroopsByType(34+k,v.airship)
			end

			GF_setTroops(34+k, v)
		end
	end
end

-- 刷新护航任务列表
function alienWeaponTradeVoApi:refreshTradeList(callback)
	local function refreshTaskCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
        	self:syncData(sData.data)
        end
        if callback then
    		callback()
    	end
	end
	socketHelper:alienWeaponRefreshTradeList(refreshTaskCallBack,1)
end

-- 获取护航任务日志
function alienWeaponTradeVoApi:requestTradeReport(callback)
	local function reportCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
        	self:syncData(sData.data)
        end
        if callback then
    		callback()
    	end
	end
	socketHelper:alienWeaponRefreshTradeList(reportCallBack,2)
end

-- 每秒检车隔天重置数据 请求初始化的护航数据
function alienWeaponTradeVoApi:requestTradeData(callback)
	local function requestCallBack(fn,data)
        G_cancleLoginLoading()
		local ret,sData=base:checkServerData(data)
		if ret==true then
			self:syncData(sData.data)
		end
		-- 回调
		if callback then
			callback()
		end
	end
    G_showLoginLoading()
	socketHelper:alienWeaponRefreshTradeList(requestCallBack,5)
end

-- 领取护航任务奖励
function alienWeaponTradeVoApi:receiveReward(callback,id)
	local function refreshTaskCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
        	self:syncData(sData.data)
        	if sData.data and sData.data.reward then
        		local reward = FormatItem(sData.data.reward)
        		G_showRewardTip(reward)
        		for k,v in pairs(reward) do
        			-- 只手动添加宝箱道具
        			if v.type=="p" then
        				G_addPlayerAward(v.type,v.key,v.id,v.num)
        			end
        		end
        	end
        end
        if callback then
    		callback()
    	end
	end
	socketHelper:alienWeaponRefreshTradeList(refreshTaskCallBack,6,id)
end

-- 放弃护航任务
function alienWeaponTradeVoApi:giveUpTask(callback,id)
	local function giveupTaskCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
        	self:syncData(sData.data)
        end
       	if callback then
    		callback()
    	end
	end
	socketHelper:alienWeaponRefreshTradeList(giveupTaskCallBack,7,id)
end

-- 护航任务出征
function alienWeaponTradeVoApi:attackTrade(callback,troopInfo)
	local function attackCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then   
            self:syncData(sData.data)
        end
       	if callback then
        	callback()
        end
    end
    -- 护航出征
    socketHelper:alienWeaponTradeAttack(attackCallBack,troopInfo)
end

-- 获取当前护航舰队的状态
-- tradeData: 舰队数据
function alienWeaponTradeVoApi:getTradeState(tradeData)
	local protectState = 0
	if tradeData.st~=nil and tradeData.et~=nil then
	    local leftTime = tradeData.et - base.serverTime
	    if leftTime>0 then
	        protectState = 1
	    else
	        protectState = 2
	    end
	end
	return protectState
end

-- 获取当前正在进行护航的任务数
function alienWeaponTradeVoApi:getTradingTaskNum()
	local tradeQueue = self:getTradeQueue()
	local taskNum = 0
	for k,v in pairs(tradeQueue) do
		local state = self:getTradeState(v)
		if state==1 or state==2 then
			taskNum = taskNum + 1
		end
	end
	return taskNum
end

-- 获取护航队列
function alienWeaponTradeVoApi:getTradeQueue()
	return self.tradeQueue
end

-- 获取今天完成的护航任务数量
function alienWeaponTradeVoApi:getCompleteTaskNum()
	return self.completeTaskNum
end

-- 获取今天已经刷新护航任务的次数
function alienWeaponTradeVoApi:getRefreshTaskNum()
	return self.refreshTaskNum
end

-- 设置今天已经刷新护航任务的次数
function alienWeaponTradeVoApi:setRefreshTaskNum(num)
	self.refreshTaskNum = num
end

-- 打开贸易护航面板
function alienWeaponTradeVoApi:showAlienWeaponTradeDialog(parent,layerNum,tabIdx)
	if tradeWarVoApi:checkSwitch() == true then
		if tradeWarVoApi:checkOpenLv() == true then
			tradeWarVoApi:showMainDialog(layerNum+1,tabIdx)
		else
			G_showTipsDialog(getlocal("tactical_lvNotEnought",{tradeWarVoApi:getOpenLv()}))
		end
		do return end
	end
	if self:checkOldTradeStatus(2) == 2 then
		do return end
	end
	require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponTradeDialog"
    local td = alienWeaponTradeDialog:new(tabIdx)
    local tbArr={getlocal("alienWeapon_trade"),getlocal("alienMines_plunder")}
    local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alienWeapon_get_title"),true,layerNum+1)
    parent:addChild(vd,layerNum+1)
end

-- 打开护航日志
function alienWeaponTradeVoApi:showTradeReportDialog(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponTradeReportDialog"
    local td=alienWeaponTradeReportDialog:new(parent)
    local tbArr={}
    local sbTitleStr=getlocal("alienWeapon_trade")..G_getLS(""," ")..getlocal("allianceWar_battleReport")
    if G_getCurChoseLanguage()=="ru" then
        sbTitleStr=getlocal("allianceWar_battleReport")
    end
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,sbTitleStr,true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end
-------------------以上贸易护航相关-------------------

-------------------以下贸易掠夺相关-------------------

-- 获取可掠夺队列
function alienWeaponTradeVoApi:getRobQueue()
	if self:checkStopRob()==true then
		return {}
	end
	return self.robQueue
end

-- 获取今天已经刷新掠夺列表的次数
function alienWeaponTradeVoApi:getRefreshRobNum()
	return self.refreshRobNum
end

-- 设置今天已经刷新掠夺列表的次数
function alienWeaponTradeVoApi:setRefreshRobNum(num)
	self.refreshRobNum = num
end

-- 获取今天剩余掠夺的次数
function alienWeaponTradeVoApi:getLeftRobNum()
	return self.leftRobNum
end

-- 获取今天购买掠夺的次数
function alienWeaponTradeVoApi:getBuyRobNum()
	return self.buyRobNum
end

-- 获取上次掠夺的玩家id
function alienWeaponTradeVoApi:getLastRobUserId()
	return self.lastRobUserId
end

-- 设置抢夺列表的过期时间
function alienWeaponTradeVoApi:setRobQueueTime(time)
	self.robQueueTime = time
end

-- 获取抢夺列表的过期时间
function alienWeaponTradeVoApi:getRobQueueTime()
	return self.robQueueTime
end

-- 是否停航时间，不可领取任务
function alienWeaponTradeVoApi:checkStopTrade()
	-- 护航任务开板时间
    local startTime = G_getWeeTs(base.serverTime) + alienWeaponTradingCfg.runTime[1]
    -- 护航任务停板时间
    local endTime = G_getWeeTs(base.serverTime) + alienWeaponTradingCfg.runTime[2]
    if (base.serverTime>=startTime and base.serverTime<=endTime) then
    	return false
	else
		return true
	end
end

-- 是否无法进行掠夺(停航开始时间往后3个小时，停止掠夺)
function alienWeaponTradeVoApi:checkStopRob()
	-- 停止掠夺的开始时间=护航的停板时间+护航一次任务的时间
	local startTime = alienWeaponTradingCfg.runTime[2]+alienWeaponTradeVoApi:getTime()
	startTime = startTime>(24*3600) and (startTime-(24*3600)) or startTime
	startTime = G_getWeeTs(base.serverTime)+startTime
	local endTime = G_getWeeTs(base.serverTime)+alienWeaponTradingCfg.runTime[1] -- 护航的开板时间
	if base.serverTime>=startTime and base.serverTime<endTime then
		return true,(endTime-base.serverTime)
	else
		return false
	end
end

-- 初始化掠夺列表
function alienWeaponTradeVoApi:initRobData(data)
	-- 停板状态无法掠夺
	if self:checkStopRob()==true then
		do return end
	end
	self.robQueue={}
	for k,v in pairs(data) do
		-- 一个护航出征舰队
		local vo=alienWeaponTradeVo:new()
		v.id=v[1]
		v.userInfo={} -- 玩家信息
		v.userInfo.name = v[2] -- 玩家名字
		v.userInfo.level = tonumber(v[3]) -- 玩家等级
		v.tid = tonumber(v[4]) -- 任务品阶
		v.troops = v[5] -- 舰队信息
		v.cr = v[6] -- 随机奖励
		v.userInfo.power = tonumber(v[7]) or 0 -- 战斗力
		v.userInfo.pic = v[8] -- 头像
		v.userInfo.aName = v[9] -- 军团名
		vo:initWithData(v)
		table.insert(self.robQueue,vo)
	end
end

-- 刷新抢夺玩家列表
function alienWeaponTradeVoApi:refreshRobList(callback)
	local function refreshRobCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
        if ret==true then
        	self:syncData(sData.data)
        end
       	if callback then
    		callback(ret)
    	end
	end
	socketHelper:alienWeaponRefreshRobList(refreshRobCallBack,1)
end

-- 请求初始化的掠夺数据
function alienWeaponTradeVoApi:requestRobData(callback)
	local time = self:getRobQueueTime()
	if (time~=nil and (base.serverTime-time)<600) or self:checkStopRob()==true then
		if callback then
			callback()
		end
		do return end
	end
	local function requestCallBack(fn,data)
        G_cancleLoginLoading()
		local ret,sData=base:checkServerData(data)
		if ret==true then
			self:setRobQueueTime(base.serverTime)
			self:syncData(sData.data)
		end
		if callback then
    		callback()
    	end
	end
    G_showLoginLoading()
	socketHelper:alienWeaponRefreshRobList(requestCallBack,3)
end

-- 此次掠夺是否需要钻石
function alienWeaponTradeVoApi:getRobCostGems()
	local retNum = 0
	if self:getLeftRobNum()<=0 then
        -- 没有购买次数了
        if self:getBuyRobNum()>=alienWeaponTradingCfg.vip4RobNum[playerVoApi:getVipLevel()+1] then
        	retNum = -1
        else
            retNum = alienWeaponTradingCfg.robNumCost[self:getBuyRobNum()+1] or 0
        end
    end
    return retNum
end

-- 掠夺玩家战斗
function alienWeaponTradeVoApi:attackRob(callback,troopInfo)
	local function attackCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
        	self:syncData(sData.data)
        	-- 有战斗数据，播放战斗
        	if sData.data.report then
	        	local dateTb={}
	            dateTb.data={}
	            dateTb.data.report=sData.data.report
	            dateTb.battleType=8
				dateTb.displayFlag=true
	            self.lastRobUserId = troopInfo.id -- 记录最近一次掠夺的玩家id
	            battleScene:initData(dateTb)
	            -- 掠夺日志未读数量+1
	            alienWeaponRobReportVoApi:setUnreadNum(alienWeaponRobReportVoApi:getUnreadNum()+1)
            
	            local reward = sData.data.report.r
	            if reward then
		            reward = FormatItem(reward)
		            for k,v in pairs(reward) do
		            	if v.type~="aw" then
		            		G_addPlayerAward(v.type,v.key,v.id,v.num)
		            	end
		            end
		        end
            end
            -- 玩家列表过期时间重置
            self:setRobQueueTime(nil)
            -- 战报需要重新请求
            alienWeaponRobReportVoApi:setFlag(-1)
        end
        if callback then
        	callback(ret,sData)
        end
    end
    -- 掠夺
    socketHelper:alienWeaponTradeRob(attackCallBack,troopInfo)
end

-- 获取被掠夺者的头像
function alienWeaponTradeVoApi:getRobHeadPic(picName)
	local firstStr = string.sub(picName,1,4)
	if firstStr=="npc_" then
		local robId = string.sub(picName,5,string.len(picName))
		-- 个位
		local geWei = math.floor(robId%10) + 1
		return 10+geWei
	else
		return tonumber(picName)
	end
end

-- 获取被掠夺者名字
function alienWeaponTradeVoApi:getRobotNameStr(name)
	local firstStr = string.sub(name,1,4)
	if firstStr=="npc_" then
		local robId = string.sub(name,5,string.len(name))
		robId = robId%1000
		-- 个位
		local geWei = math.floor(robId%10) + 1
		-- 十位
		local shiWei = math.floor((robId%100)/10) + 1
		-- 百位
		local baiWei = math.floor(robId/100) + 1
		baiWei = (geWei+shiWei+baiWei)%10 + 1 -- 百位数字容易重复，所以再加一层算法
		local robName = getlocal("alienWeapon_npc_name_1_"..geWei)..getlocal("alienWeapon_npc_name_2_"..shiWei)..getlocal("alienWeapon_npc_name_3_"..baiWei)
		return robName
	else
		return name
	end
end

-- 打开掠夺日志
function alienWeaponTradeVoApi:showRobReportDialog(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponRobReportDialog"
    local td=alienWeaponRobReportDialog:new(parent)
    local tbArr={}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("help4_t3_t3")..G_getLS(""," ")..getlocal("allianceWar_battleReport"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end
-------------------以上贸易掠夺相关-------------------

-- 显示部队设置界面
-- taskId:护航任务的id=1~3，或者掠夺id=userid  或者神秘探索部队id=5
-- isDisplay:是否为展示部队信息界面
function alienWeaponTradeVoApi:showSetTroopDialog(taskId,layerNum,isDisplay,useGems)
	require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponTroopDialog"
	local td = alienWeaponTroopDialog:new(taskId,layerNum,isDisplay,useGems)
	local tbArr={}
	local titleStr=getlocal("fleetCard")
	if isDisplay==true then
		titleStr=getlocal("forceInformation")
	end
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,titleStr,true,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 奖励图标显示左上角标记  额外奖励加倍或者被掠夺减少奖励
-- 此方法所需的图片是局部加载的，目前只支持异星武器的贸易接口使用
-- showType： 1增加  2减少
-- showNum：增加或减少的倍数
function alienWeaponTradeVoApi:showLeftTopFlag(parent,showType,showStr)

	if showType==nil or showStr==nil then
		do return end
	end

	local flagSp = CCSprite:createWithSpriteFrameName("protect_left_top_bg_"..showType..".png")
    flagSp:setAnchorPoint(ccp(0,1))
    flagSp:setPosition(ccp(0,parent:getContentSize().height))
    parent:addChild(flagSp,1)

    local flagLb = GetTTFLabel(showStr,20)
    flagLb:setAnchorPoint(ccp(0.5,0.5))
    flagLb:setPosition(ccp(flagSp:getContentSize().width*0.31,flagSp:getContentSize().height*0.69))
    flagLb:setRotation(-45)
    flagSp:addChild(flagLb,1)
end

-- 显示护航队列小面板
function alienWeaponTradeVoApi:showTradeQueueSmallDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponTradeQueueSmallDialog"
    local td=alienWeaponTradeQueueSmallDialog:new()
    td:init(layerNum)
end

-- 老版护航 0=正常开启 1=等待关闭 2=已关闭
function alienWeaponTradeVoApi:checkOldTradeStatus(flag)
	local time = G_getSwitch("oldTradeTurnOff")
	if time ~= nil and time > 0 then
		if base.serverTime < time then
			if flag and (flag == 0 or flag == 1) then
				local dt = time - base.serverTime
				local dtStr = GetTimeStrForFleetSlot(dt)
				G_showTipsDialog(getlocal("tradeWar_oldTradePrompt1",{dtStr}))
			end
			return 1
		else
			if flag and (flag == 0 or flag == 2) then
				G_showTipsDialog(getlocal("tradeWar_oldTradePrompt2"))
			end
			return 2
		end
	end
	return 0
end











