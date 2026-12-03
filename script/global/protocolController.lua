protocolController={
	requestArr=nil, --请求队列
    -- isSending=false, --当前是否在发送请求状态
    delay=3, --请求延迟时间
    ctime=-1, --计数器
    addRequestListener=nil, --添加请求队列的监听器
}

function protocolController:init()
	local function addRequestMsg(event,data)
        if data then
        	local cmd=data.cmd
        	local params=data.params or {}
        	local callback=data.callback
        	if cmd then
        		self:addRequest(cmd,params,callback)
        	end
        end
    end
    self.addRequestListener=addRequestMsg
    eventDispatcher:addEventListener("protocolController.addRequest",addRequestMsg)
    
    -- 海域争夺战 登陆之后请求数据
    if allianceDomainVoApi:checkIsLastDay()==true then
    	local cmd = "territory.seawar.applyList"
    	local params = {aid=playerVoApi:getPlayerAid()}
    	local function requestCallBack(fn,data)
	        local ret,sData = base:checkServerData(data)
	        if ret==true then
	        	-- 敌军来袭列表
	        	if sData.data.alertList then
	        		allianceDomainVoApi:setLastRequestEnemyTime(sData.data.alertList)
	        	end

	        	-- 地图状态列表
	        	if sData.data.statusList then
	        		allianceDomainVoApi:initBuildStatusOfWar(sData.data.statusList)
	        	end

	        	-- 海域战争报名列表
	        	if sData.data.applyList then
	        		allianceDomainVoApi:initDomainWarSignUpList(sData.data.applyList)
	        	end

	        	-- 自己军团是否已经报名
	        	if sData.data.applyFlag==1 then
	        		allianceDomainVoApi:setDomainWarSignUpFlag(true)
	        	else
	        		allianceDomainVoApi:setDomainWarSignUpFlag(false)
	        	end
	        end
	    end
    	self:addRequest(cmd,params,requestCallBack)
    end

    -- 大飞机
    if planeVoApi:needInitData()==true then
    	local cmd,params,callback=planeVoApi:getPlaneRequest()
    	self:addRequest(cmd,params,callback)
    	if planeOverLoadVoApi and planeOverLoadVoApi:checkIsOpen() == 1 then
    		local cmd,params,callback=planeOverLoadVoApi:getPlaneOverLoadRequest()
	    	self:addRequest(cmd,params,callback)
	    end
    end

    -- 精英战舰
    if eliteShipVoApi:isOpen()==true and eliteShipVoApi:checkInit()==false then
    	local cmd,params,requestCallBack = eliteShipVoApi:getEliteShipRequest()
    	self:addRequest(cmd,params,requestCallBack)
    end

    -- 全服的军团集结队列数据
    if base.fireLandSwitch==1 and fireLandVoApi:getAllGatherSlot()==nil then
    	local function requestCallBack(fn,data)
        	base:checkServerData(data)
        	-- 刷新全服队列的行军路线
        	attackTankSoltVoApi:refreshAllAttackTankSlotsHasGather()
	    end
    	protocolController:addRequest("fireland.gather.getqueues",{},requestCallBack)
    end
    
    -- 战舰涂装
    if boatSkinVoApi:isOpen()==true then
    	local cmd,params,requestCallBack = boatSkinVoApi:getBoatSkinRequest()
    	self:addRequest(cmd,params,requestCallBack)
    end

    if base.dnews==1 and dailyNewsVoApi then
    	local cmd,params,callback=dailyNewsVoApi:getDailyNewsRequest()
    	self:addRequest(cmd,params,callback)
    end
    	
    -- 领奖期，可领奖数据
    if allianceDomainVoApi:getDomainWarStatus()==4 then
    	local cmd = "territory.seawar.get"
    	local params = {aid=playerVoApi:getPlayerAid()}
    	local function requestCallBack(fn,data)
	        local ret,sData = base:checkServerData(data)
	        if ret==true then
	        	-- 排行
	        	allianceDomainVoApi:setDomainWarMyAllianceRank(sData.data.myAranking)
	        	allianceDomainVoApi:setDomainWarMySelfRank(sData.data.myUranking)
	        	-- 是否可领奖
	        	allianceDomainVoApi:setMyAllianceReward(sData.data.areward)
	        	allianceDomainVoApi:setMySelfReward(sData.data.ureward)
	            -- 积分
	            if sData.data.warscore then
	            	allianceDomainVoApi:setDomainWarAlliancePoint(sData.data.warscore[2])
	            	allianceDomainVoApi:setDomainWarPersonPoint(sData.data.warscore[1])
	            end
	            
	        end
	    end
    	self:addRequest(cmd,params,requestCallBack)
    end

    -- 海域科技
    if domainTechVoApi:checkOpen()==true then
    	local function requestCallBack(fn,data)
	        base:checkServerData(data)
	    end
    	self:addRequest("user.personalcore.init",{},requestCallBack)
    	self:addRequest("territory.tech.info",{},requestCallBack)
    end


    -- 异星战略
    if alienArmsVoApi:isOpen()==true then
    	local cmd = "alien.alienarms.init"
    	local params = {}
    	local function requestCallBack(fn,data)
	        local ret,sData = base:checkServerData(data)
	        if ret==true then         
	        end
	    end
    	self:addRequest(cmd,params,requestCallBack)
    end 

    -- 跨平台战
    if platWarVoApi:checkOpen()==true then
    	local function requestCallBack(fn,data)
	       local bRet, sData = base:checkServerData(data)
	       if bRet == true then
	       		platWarVoApi:initWarInfoData(sData)
	       end
	    end
    	self:addRequest("crossplatwar.crossinit",{},requestCallBack)
    end
end

function protocolController:addRequest(cmd,params,callback)
	if self.requestArr==nil then
		self.requestArr={}
	end
	table.insert(self.requestArr,{cmd,params,callback})
end

function protocolController:removeRequest()
	if self.requestArr and self.requestArr[1] then
		table.remove(self.requestArr,1)
	end
end

function protocolController:realRequest()
	if self.requestArr and self.requestArr[1] then
		local cmd=self.requestArr[1][1]
		local params=self.requestArr[1][2]
		local callback=self.requestArr[1][3]
		if (cmd == "alliance.helplist" or cmd == "achallenge.get") and allianceVoApi:getSelfAlliance() == nil then
			do return end
		end
		-- print("cmd==",cmd)
		-- G_dayin(params)
		-- print(callback)
		socketHelper:request(cmd,params,callback)
	end
end

function protocolController:tick()
	if base.protocolControllerSwitch~=1 then
		do return end
	end
	if self.requestArr and self.requestArr[1] then
		if self.ctime==-1 or (self.ctime>=self.delay) then
			self:realRequest()
			self:removeRequest()
			self.ctime=0
		else
			self.ctime=self.ctime+1
		end
	else
		self.ctime=-1
	end
end

function protocolController:clear()
	self.requestArr=nil
    self.ctime=-1
    eventDispatcher:removeEventListener("protocolController.addRequest",self.addRequestListener)
    self.addRequestListener=nil
	-- self.isSending=false
end