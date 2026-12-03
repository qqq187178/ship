killRaceTroopPoolDialog=commonDialog:new()

function killRaceTroopPoolDialog:new(parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.refreshListener = nil

    nc.troopTv = nil
    nc.troopPoolTb = nil
    nc.tankRowNum = 0 -- 显示所有坦克需要的行数，一行显示三辆坦克
    nc.tankRowHeight = 250 -- 一行坦克的高度
    nc.parent = parent
    return nc
end

--用户处理特殊需求,没有可以不写此方法
function killRaceTroopPoolDialog:doUserHandler()
    self.topforbidSp:setPosition(ccp(-9999,-9999))
    self.bottomforbidSp:setPosition(ccp(-9999,-9999))
	self:initContent()
end

-- 初始化
function killRaceTroopPoolDialog:initContent()
	
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

	self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-300))
	self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,(self.bgLayer:getContentSize().height-81)/2+5))

    local fontBg1 = CCSprite:createWithSpriteFrameName("killRace_header_bg.png")
    fontBg1:setAnchorPoint(ccp(0.5,0.5))
    fontBg1:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-140))
    self.bgLayer:addChild(fontBg1)

	local fontSize = 25
	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
		fontSize = 22
	end
	-- 当前段位
	local fontLb1 = GetTTFLabel(getlocal("killRace_now_grade").."："..killRaceVoApi:getGradeName(killRaceVoApi:getNowGrade(),killRaceVoApi:getNowQueue()),G_t11)
	fontLb1:setAnchorPoint(ccp(0.5,0.5))
	fontLb1:setPosition(getCenterPoint(fontBg1))
	fontBg1:addChild(fontLb1)

	local function infoHandler()
	   	local td=smallDialog:new()
        local str1 = getlocal("killRace_troop_info_1")
        local str2 = getlocal("killRace_troop_info_2")
        local str3 = getlocal("killRace_troop_info_3")
        local str4 = getlocal("killRace_troop_info_4")
        local str5 = getlocal("killRace_troop_info_5")
        local str6 = getlocal("killRace_troop_info_6")
        if killRaceVoApi:getSeason()<5 then
        else
            str5 = getlocal("killRace_troop_info_7")
            str6 = getlocal("killRace_troop_info_8")
        end
        local tabStr = {" ",str6,str5,str4,str3,str2,str1," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
	end
	local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",infoHandler,11)
	infoItem:setPosition(ccp(G_VisibleSizeWidth-60,G_VisibleSizeHeight-140))

	-- 底部提示语
	local fontLb2 = GetTTFLabelWrap(getlocal("killRace_troop_buy_desc"),G_t15,CCSizeMake(G_VisibleSizeWidth-300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	fontLb2:setAnchorPoint(ccp(0,0.5))
	fontLb2:setPosition(ccp(30,60))
    -- fontLb2:setColor(G_ColorServerLocalBlue)
	self.bgLayer:addChild(fontLb2)

	-- 兑换记录
	local function buyHandler()
		if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
	   	killRaceVoApi:showTroopBuyRecordDialog(self.layerNum+1)
	end
	local buyRecordItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",buyHandler,nil,getlocal("killRace_troop_buy_record"),25)
	buyRecordItem:setPosition(ccp(G_VisibleSizeWidth*4/5+10,60))
	
	local menu = CCMenu:createWithItem(infoItem)
	menu:addChild(buyRecordItem)
	menu:setPosition(ccp(0,0))
	menu:setTouchPriority(-(self.layerNum-1)*20-7)
	self.bgLayer:addChild(menu)

	self:refreshTroopPool()

    self.tvContentWidth = self.panelLineBg:getContentSize().width-10
    self.tvContentHeight = self.panelLineBg:getContentSize().height-10

	local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0
    self.troopTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvContentWidth,self.tvContentHeight),nil)
    self.troopTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.troopTv:setPosition(ccp((self.bgLayer:getContentSize().width-self.panelLineBg:getContentSize().width)/2+5,(self.bgLayer:getContentSize().height-self.panelLineBg:getContentSize().height-81)/2+10))
    self.bgLayer:addChild(self.troopTv)
    self.troopTv:setMaxDisToBottomOrTop(120)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setAnchorPoint(ccp(0.5,0))
    topForbidSp:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-180))
    topForbidSp:setTouchPriority(-(self.layerNum-1)*20-6)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp,1)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setAnchorPoint(ccp(0.5,1))
    bottomForbidSp:setPosition(ccp(self.bgSize.width/2,self.troopTv:getPositionY()-5))
    bottomForbidSp:setTouchPriority(-(self.layerNum-1)*20-6)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp,1)

    if G_isNull(self.closeBtn) == false then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    -- 引导下一步
    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==36)then
        otherGuideMgr:toNextStep(37)
    end
end

function killRaceTroopPoolDialog:refreshTroopPool()
    -- 获取兵池数据
    self.troopPoolTb = killRaceVoApi:getTroopPool()
    if self.troopPoolTb~=nil then
        -- 兵池所有舰队种类数
        local count=SizeOfTable(self.troopPoolTb)
        -- 一行摆放三个，需要多少行
        self.tankRowNum=math.ceil(count/3)
    end
end

function killRaceTroopPoolDialog:initTableView()

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function killRaceTroopPoolDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        if self.tvContentHeight<(self.tankRowNum*self.tankRowHeight) then
        	tmpSize=CCSizeMake(self.tvContentWidth,self.tankRowNum*self.tankRowHeight)
        else
        	tmpSize=CCSizeMake(self.tvContentWidth,self.tvContentHeight) 
        end
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellWidth,cellHeight = self.tvContentWidth,self.tvContentHeight
		if cellHeight<(self.tankRowNum*self.tankRowHeight) then
        	cellWidth = self.tvContentWidth
        	cellHeight = self.tankRowNum*self.tankRowHeight
        end
		local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
		backSprie:setContentSize(CCSizeMake(cellWidth,cellHeight))
		backSprie:ignoreAnchorPointForPosition(false)
		backSprie:setAnchorPoint(ccp(0,0))
		backSprie:setIsSallow(false)
		backSprie:setOpacity(0)
		backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
		cell:addChild(backSprie,1)

        -- 限制舰队的id数组  k=tankid,v=true：限制
        local lockFleedTb = {}
		local function touch(object,name,tag)
	        if self and self.tv and self.tv:getIsScrolled()==true then
	            do
	                return
	            end
	        end
	        if G_checkClickEnable()==false then
	            do
	                return
	            end
	        else
	             base.setWaitTime=G_getCurDeviceMillTime()
	        end
	        PlayEffect(audioCfg.mouseClick)
            if lockFleedTb[tag]==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_troop_grade_lock"),28)
                do return end
            end
            local function buyCallBack()
                if self.troopTv then
                    self:refreshTroopPool()
                    self.troopTv:reloadData()
                end
            end
            if tag then
                killRaceVoApi:showTroopExchangeSmallDialog(self.layerNum+1,tag,buyCallBack)
            end
		end
        local numX=0 -- 水平数量idx
        local numY=0 -- 垂直数量idx
		if self.troopPoolTb~=nil then
           	for k,v in pairs(self.troopPoolTb) do
           		local tankId = v[1]
				local sprite = LuaCCSprite:createWithSpriteFrameName(tankCfg[tankId].icon,touch)
				sprite:setAnchorPoint(ccp(0.5,0.5))
				sprite:setTag(tankId)
				sprite:setIsSallow(true)
				sprite:setTouchPriority((-(self.layerNum-1)*20-3))
				local wid = sprite:getContentSize().width    
				sprite:setPosition(24+wid/2+wid*numX+45*numX,cellHeight-self.tankRowHeight/2+30-numY*self.tankRowHeight)
				sprite:setScale(1)
				cell:addChild(sprite,2)

				local soldiersLbName = GetTTFLabelWrap(getlocal(tankCfg[tankId].name),G_t5,CCSizeMake(24*7,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
				soldiersLbName:setAnchorPoint(ccp(0.5,1))
				soldiersLbName:setPosition(ccp(wid/2,-35))
				sprite:addChild(soldiersLbName,2)

				local capInSet = CCRect(15, 15, 1, 1)
				local function touchClick(hd,fn,idx)
				end

				local numSprie =LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBg.png",capInSet,touchClick)
				numSprie:setContentSize(CCSizeMake(130,36))
				numSprie:ignoreAnchorPointForPosition(false)
				numSprie:setPosition(ccp(wid/2,-16))
				numSprie:setTag(1000+idx)
				numSprie:setIsSallow(false)
				numSprie:setTouchPriority(-42)
				sprite:addChild(numSprie,1)

               	local soldiersLbNum = GetTTFLabel(v[2],G_t11)
                soldiersLbNum:setAnchorPoint(ccp(0.5,0.5))
                soldiersLbNum:setPosition(ccp(wid/2,-16))
                soldiersLbNum:setTag(2)
                sprite:addChild(soldiersLbNum,2)
                
                -- 段位未限制的舰队
                if v[3]~=true then

                    -- 不足一组船数量为红色
                    if v[2]<killRaceCfg.troopsNum then
                        soldiersLbNum:setColor(G_ColorRed)
                    end

                    -- 加号图标
                    local addSp=CCSprite:createWithSpriteFrameName("killRace_troop_add.png")
    				addSp:setPosition(ccp(sprite:getContentSize().width-addSp:getContentSize().width/2-5,addSp:getContentSize().height/2+5))
    				addSp:setOpacity(200)
                    sprite:addChild(addSp,1)

                    -- 显示舰队信息
                    local function showInfoHandler(hd,fn,idx)
                        if self.troopTv:getScrollEnable()==true and self.troopTv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            require "luascript/script/game/scene/gamedialog/killRace/killRaceFleetInfoDialog"
                            killRaceFleetInfoDialog:create(nil,tankId,self.layerNum+1,true)
                        end
                    end
                    local tipItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfoHandler,nil,nil,nil)
                    local spScale=0.8
                    tipItem:setScale(spScale)
                    local tipMenu = CCMenu:createWithItem(tipItem)
                    tipMenu:setPosition(ccp(tipItem:getContentSize().width/2*spScale-3,sprite:getContentSize().height-tipItem:getContentSize().width/2*spScale))
                    tipMenu:setTouchPriority(-(self.layerNum-1)*20-4)
                    sprite:addChild(tipMenu,5)
                else-- 段位限制
                    sprite:setColor(G_ColorGray)
                    lockFleedTb[tankId] = true
                end
                -- 偏移
               	numX=numX+1
               	if numX>2 then
					numX=0
					numY=numY+1
               	end
            end
       	end
        return cell
   	elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
   	elseif fn=="ccTouchMoved" then
        self.isMoved=true
   	elseif fn=="ccTouchEnded"  then
       
   	end
end

function killRaceTroopPoolDialog:tick()

end

function killRaceTroopPoolDialog:dispose()
	self.troopTv = nil
    self.troopPoolTb = nil
    self.tankRowNum = 0 -- 显示所有坦克需要的行数，一行显示三辆坦克
    self.tankRowHeight = 250 -- 一行坦克的高度
    if self.parent and self.parent.backToMainDialogHandler then
        self.parent:backToMainDialogHandler()
        self.parent = nil
    end
    self = nil
    -- 引导下一步
    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==38)then
        otherGuideMgr:toNextStep(39)
    end
end