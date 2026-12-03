allianceWar2DetailTab1={}

function allianceWar2DetailTab1:new(id,cityData)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.bgLayer=nil
	self.layerNum=nil
	self.isToday=nil
    self.height = 140
    self.id=cityData.id --  战场类型1和2
    self.cityData=cityData
    self.flag=false -- 是否是报名的城市，是的话取用户身上的数据，不是取0

	return nc
end

function allianceWar2DetailTab1:init(layerNum,addH)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
    -- print("++++++++++self.id",self.id)
    if self.id==nil then
        self.id=1
    end
	if addH then
		self.addH=addH
	else
		self.addH=0
	end

	self:initLayer()
    self:initTableView()
    

	return self.bgLayer
end

function allianceWar2DetailTab1:initLayer()
    local jpgBkg=G_addSp_noPlist(self.bgLayer, "public/allianceWarNew/allianceWarNew_infoBkg.jpg", ccp(G_SW*0.5,G_SH-80), {anchorCcp=ccp(0.5,1), childNum=0})

    local sy=G_getPy(jpgBkg)-G_getH(jpgBkg)
    local cityName=getlocal(allianceWar2Cfg.city[self.cityData.id].name)
    local titleBg1 = G_addSp(self.bgLayer, ccp(G_SW*0.5,sy), "allianceWarNew_info_cellBkg1.png", {anchorCcp=ccp(0.5,1), chilNum=0} )
    G_addLb(titleBg1,ccp(G_SW*0.5,G_getH(titleBg1)-25), getlocal("allianceWar2_reward1_title",{cityName}), 22, {anchorCcp=ccp(0.5, 0.5)})

    local function helpInfo(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
            PlayEffect(audioCfg.mouseClick)
            local tabStr={};
            local tabColor ={};
            local td=smallDialog:new()
            tabStr = {"\n",getlocal("allianceWar2_detail_tip3",{allianceWar2Cfg.winDonate,allianceWar2Cfg.failDonate,allianceWar2Cfg.mvpDonate,allianceWar2Cfg.maxTankDonate}),getlocal("allianceWar2_detail_tip2",{allianceWar2Cfg.winExp[self.cityData.id],allianceWar2Cfg.winExp[self.cityData.id]}),getlocal("allianceWar2_detail_tip1"),"\n"}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5,{nil,nil,nil,nil})
            sceneGame:addChild(dialog,self.layerNum+1)
        end
       
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",helpInfo,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-4)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth-10,G_SH-180))
    self.bgLayer:addChild(menuDesc,2)

    local reward=allianceWar2Cfg["reward" .. self.id].reward
    local rewardItem=FormatItem(reward,nil,true)
    for k,v in pairs(rewardItem) do

    	local function touchPropInfo()
            local flag=false
            if v.num==0 then
                flag=true
            end
            propInfoDialog:create(sceneGame,v,self.layerNum+1,nil,nil,nil,nil,nil,nil,flag)
        end
    	local iconSp,scale=G_getItemIcon(v,90,nil,self.layerNum+1,touchPropInfo)
    	iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
    	iconSp:setPosition(75+(k-1)*120,sy-120)
    	self.bgLayer:addChild(iconSp,3)

        if v.num~=0 then
            local numLabel=GetTTFLabel("x"..v.num,G_t11)
            numLabel:setAnchorPoint(ccp(1,0))
            numLabel:setPosition(iconSp:getContentSize().width-5, 5)
            numLabel:setScale(1/scale)
            iconSp:addChild(numLabel,1)
        end
    end

    local orangeH=G_getPy(titleBg1)-G_getH(titleBg1)+20
    local cityName=getlocal(allianceWar2Cfg.city[self.cityData.id].name)
    local titleBg2 = G_addSp(self.bgLayer, ccp(G_SW*0.5,orangeH), "allianceWarNew_info_cellBkg2.png", {anchorCcp=ccp(0.5,1), chilNum=0} )
    G_addLb(titleBg2,ccp(G_SW*0.5,G_getH(titleBg2)-25), getlocal("allianceWar2_reward2_title",{cityName}), 22, {anchorCcp=ccp(0.5, 0.5)})
    self.tvY = G_getPy(titleBg2) - 110

    local rewardDes=getlocal("allianceWar2_reward_notion",{getlocal("email_email")})
    if base.rewardcenter==1 then
        rewardDes=getlocal("allianceWar2_reward_notion",{getlocal("rewardCenterTitle")})
    end
    self.rewardLb=G_addWrapLb(self.bgLayer,ccp(20,30), rewardDes, G_getLS(20,18), G_SW-40, {anchorCcp=ccp(0, 0.5), fColor=G_ColorOrange, lbType="center"})
end

function allianceWar2DetailTab1:initTableView()
    local targetCity = allianceWar2VoApi:getTargetCity()
    if targetCity and targetCity==self.cityData.id then
        self.flag=true
        -- print("++++++4444++++++++")
    end

    local function callback( ... )
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callback)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, self.tvY),nil)
    self.tv:setPosition(ccp(0,60))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(self.tv,3)
    self.tv:setMaxDisToBottomOrTop(120)

end


function allianceWar2DetailTab1:eventHandler(handler,fn,idx,cel)
  	if fn=="numberOfCellsInTableView" then
  		return SizeOfTable(allianceWar2Cfg.task)+1
  	elseif fn=="tableCellSizeForIndex" then
    	return  CCSizeMake(G_SW,self.height)
  	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

        local cbk = G_addScale9Sp(cell, ccp(10,self.height), "allianceWarNew_cellBkg2.png", CCRect(14,14,1,1), CCSizeMake(G_SW-40,135), {anchorCcp=ccp(0,1), chilNum=1} )


        local fontSize = G_getLS(22,20)

        if idx==0 then
            local reward={p={{p974=1}}}
            local rewardItem=FormatItem(reward)

            local function touchPropInfo()
                propInfoDialog:create(sceneGame,rewardItem[1],self.layerNum+1,nil,nil,nil,nil,nil,nil,true)
            end
            -- print("iconsp 111",rewardItem[1].pic)
            local iconSp,scale=G_getItemIcon(rewardItem[1],100,nil,self.layerNum+1,touchPropInfo,self.tv)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
            iconSp:setAnchorPoint(ccp(0,0.5))
            iconSp:setPosition(20,self.height/2)
            cbk:addChild(iconSp)

            G_addWrapLb(cbk,ccp(140,self.height*0.5), getlocal("allianceWar2_donate_des"), 20, G_SW-20, {anchorCcp=ccp(0, 0.5)})
            return cell
        end

        local tid="t" .. (idx)
        local reward=allianceWar2Cfg.taskreward[self.id][tid][1]
        local rewardItem=FormatItem(reward)

        local titleBkg=G_addSp(cbk, ccp(0, G_getH(cbk)), "allianceWarNew_cellTitleBkg2.png", {anchorCcp=ccp(0,1)})

        for k,v in pairs(rewardItem) do
            local iconSp,scale=G_getItemIcon(v,80,true,self.layerNum+1,nil,self.tv)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
            iconSp:setAnchorPoint(ccp(0,0))
            iconSp:setPosition(20+(k-1)*100,5)
            cbk:addChild(iconSp)

            local numLabel=GetTTFLabel("x"..v.num,G_t11)
            numLabel:setAnchorPoint(ccp(1,0))
            numLabel:setPosition(iconSp:getContentSize().width-5, 5)
            numLabel:setScale(1/scale)
            iconSp:addChild(numLabel,1)
        end
        

        local haveNum=0
        if self.flag then
            local haveTask=allianceWar2VoApi:getBattlefieldUser()["task"] or {}
            haveNum=haveTask[tid] or 0
        end
		
        local desStr=getlocal("allianceWar2_" .. allianceWar2Cfg.task[tid][2],{allianceWar2Cfg.task[tid][1]}).."("..haveNum.."/"..allianceWar2Cfg.task[tid][1]..")"
        local desLb=G_addWrapLb(titleBkg,ccp(10,G_getH(titleBkg)*0.5), desStr, 20, G_SW-20, {anchorCcp=ccp(0, 0.5)})
		
		return cell
  	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
  	elseif fn=="ccTouchMoved" then
		self.isMoved=true
  	elseif fn=="ccTouchEnded"  then

  	end
end


function allianceWar2DetailTab1:refresh()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function allianceWar2DetailTab1:tick()
end

function allianceWar2DetailTab1:dispose()
end