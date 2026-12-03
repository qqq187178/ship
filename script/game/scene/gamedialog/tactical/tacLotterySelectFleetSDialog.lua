-- 战术组件探宝 选择舰队小面板
tacLotterySelectFleetSDialog=smallDialog:new()

function tacLotterySelectFleetSDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.keyTable = nil -- 舰队顺序table，里面只有key
    self.shipTable = nil -- 舰队数据table，里面是键值对
	self.troopNum = nil
	self.selectedTid = nil
	require "luascript/script/config/gameconfig/relativeCfg"
	return nc
end

function tacLotterySelectFleetSDialog:init(selectedTid,tNum,layerNum,parentCallBack,peakArenaBuff)
	self.isTouch=nil
	self.isUseAmi = true
	self.layerNum=layerNum
	self.troopNum = tNum
	self.selectedTid = selectedTid
	self.peakArenaBuff = peakArenaBuff

	self.bgSize=CCSizeMake(600,G_VisibleSizeHeight-(self.peakArenaBuff~=nil and 410 or 450))

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end

    -- 非面板区域的阴影
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    self.dialogLayer:addChild(touchDialogBg,1)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))

    --以下代码处理上下遮挡层
    local topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),close)
    topforbidSp:setTouchPriority(-(layerNum-1)*20-6)

    local bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),close)
    bottomforbidSp:setTouchPriority(-(layerNum-1)*20-6)

    topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,(G_VisibleSizeHeight-self.bgSize.height)/2+55))
    topforbidSp:setAnchorPoint(ccp(0,1))
    topforbidSp:setPosition(0,G_VisibleSizeHeight)
    self.dialogLayer:addChild(topforbidSp,3)

    bottomforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,(G_VisibleSizeHeight- self.bgSize.height)/2 + 110))
    bottomforbidSp:setAnchorPoint(ccp(0,0))
    bottomforbidSp:setPosition(0,0)
    self.dialogLayer:addChild(bottomforbidSp,4)
    topforbidSp:setVisible(false)
    bottomforbidSp:setVisible(false)
    --以上代码处理上下遮挡层

	-- 内容
	self:initContent(parentCallBack)

	self:show()

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	return self.dialogLayer
end

function tacLotterySelectFleetSDialog:initContent(parentCallBack)
	-- 背景
	local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    backSprie:setContentSize(CCSize(self.bgSize.width-20,self.bgSize.height-55-(self.peakArenaBuff~=nil and 150 or 110)))
   	backSprie:setAnchorPoint(ccp(0,0))
   	backSprie:setPosition(10,(self.peakArenaBuff~=nil and 150 or 110))
    self.bgLayer:addChild(backSprie)
		
    local bgWidth = backSprie:getContentSize().width
    local bgHeight = backSprie:getContentSize().height

    local fontSize = 24
	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
		fontSize = 22
	end

	-- 标题
    local titleLb = GetTTFLabelWrap(getlocal("choiceFleet"),fontSize,CCSizeMake(280,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-23))
    self.bgLayer:addChild(titleLb)

	-- 当前兵池
	self.keyTable,self.shipTable = tacticalVoApi:getCanSelectShips()

	-- 兵池所有舰队种类数
    local cellNum=SizeOfTable(self.keyTable)
    -- 一行摆放三个，需要多少行
    cellNum=math.ceil(cellNum/3)
	local tableView = nil
   	local cellHeight = 240
	local function callBack(handler,fn,idx,cel)
       	if fn=="numberOfCellsInTableView" then
			return 1
   		elseif fn=="tableCellSizeForIndex" then
       		return CCSizeMake(bgWidth,cellHeight*cellNum)
   		elseif fn=="tableCellAtIndex" then
			local cell=CCTableViewCell:new()
			cell:autorelease()

			if self.keyTable~=nil then

				local numX=0
				local numY=0
				-- 选中的效果-边框
				local selectBorderSp
				-- 选中的效果-数量
				local soldiersSelectedLbNum
				-- 选中的效果-数量背景
				local selectedBgSp
				if numX==0 and numY==0 then
					-- 选中的效果-边框
					selectBorderSp=CCSprite:createWithSpriteFrameName("TeamTankSelected.png")
					selectBorderSp:setScale(145/selectBorderSp:getContentSize().width)
					cell:addChild(selectBorderSp,3)
					-- 选中的效果-数量
					soldiersSelectedLbNum = GetTTFLabel(" ",24)
					cell:addChild(soldiersSelectedLbNum,4)
					-- 选中的效果-数量背景
				   	selectedBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBgSelected.png",CCRect(15, 15, 1, 1),function()end)
				   	selectedBgSp:setContentSize(CCSizeMake(80,36))
				   	selectedBgSp:setScale(0.9)
					cell:addChild(selectedBgSp,3)

					if self.selectedTid==nil then
						selectBorderSp:setPosition(ccp(0,-99999))
						soldiersSelectedLbNum:setPosition(ccp(0,-99999))
						selectedBgSp:setPosition(ccp(0,-99999))
					end
           		end

				-- 点击舰船，如果数量不足一组，则弹出补兵界面，否则直接上阵
		   		local function touch(object,name,tag)
		        	if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==false then
			            PlayEffect(audioCfg.mouseClick)
		            	-- 此船总数量
						local fleetNum = self.shipTable[tag][1]
						if fleetNum>=self.troopNum then
				        	-- 将所有舰队的数量都回归拥有值
				            for k,v in pairs(self.keyTable) do
				                local spriteL=cell:getChildByTag(v.key)
				                local lb=spriteL:getChildByTag(2)
				                lb=tolua.cast(lb,"CCLabelTTF")
				                lb:setString(tostring(self.shipTable[v.key][1]))
				            end
				            -- 找到舰队精灵
				            local touchSp=cell:getChildByTag(tag)
				            self.selectedTid = tag
				            selectBorderSp:setPosition(touchSp:getPosition())
				            -- 找到舰队数量lable
				            local soldiersLbNum=touchSp:getChildByTag(2)
				            soldiersLbNum=tolua.cast(soldiersLbNum,"CCLabelTTF")
				            local soldierCount=fleetNum-self.troopNum
				            -- 设置剩余数量
				            soldiersLbNum:setString(soldierCount)
				            -- 设置选中效果
				            soldiersSelectedLbNum:setString(self.troopNum)
				            soldiersSelectedLbNum:setPosition(ccp(touchSp:getPositionX(),touchSp:getPositionY()-45))
				        	selectedBgSp:setPosition(ccp(touchSp:getPositionX(),touchSp:getPositionY()-45))
				        
				        	if self.peakArenaBuff~=nil and self.upgradePercentLb then
				        		self.upgradePercentLb:setString(getlocal("peakArena_upgradePercent",{peakArenaVoApi:getUpgradePercentStr(self.selectedTid,self.peakArenaBuff)}))
				        	end
				        end
			        end
		        end
       		
           		for k,v in pairs(self.keyTable) do
               		local tankId = v.key
					local sprite = LuaCCSprite:createWithSpriteFrameName(tankCfg[tankId].icon,touch)
					sprite:setAnchorPoint(ccp(0.5,0.5))
					sprite:setTag(tankId)
					sprite:setIsSallow(true)
					sprite:setTouchPriority((-(self.layerNum-1)*20-3))
					local wid = 150 
					local spriteScale = 130/sprite:getContentSize().width
					sprite:setPosition(20+wid/2+wid*numX+45*numX,cellHeight*cellNum+30-cellHeight/2-numY*cellHeight)
					sprite:setScale(spriteScale)
					cell:addChild(sprite,2)

					local soldiersLbName = GetTTFLabelWrap(getlocal(tankCfg[tankId].name),G_getLS(22,18),CCSizeMake(140,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
					soldiersLbName:setAnchorPoint(ccp(0.5,1))
					soldiersLbName:setPosition(ccp(sprite:getContentSize().width/2,-48))
					soldiersLbName:setScale(1/spriteScale)
					sprite:addChild(soldiersLbName,2)

					local numSprie =LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBg.png",CCRect(15, 15, 1, 1),function()end)
					numSprie:setContentSize(CCSizeMake(130,36))
					numSprie:setAnchorPoint(ccp(0.5,0.5))
					numSprie:setPosition(ccp(sprite:getContentSize().width/2,-28))
					numSprie:setScale(1/spriteScale)
					sprite:addChild(numSprie,1)

	               	local soldiersLbNum = GetTTFLabel(self.shipTable[tankId][1],26)
	                soldiersLbNum:setAnchorPoint(ccp(0.5,0.5))
	                soldiersLbNum:setPosition(ccp(sprite:getContentSize().width/2,-28))
	                soldiersLbNum:setScale(1/spriteScale)
	                soldiersLbNum:setTag(2)
	                sprite:addChild(soldiersLbNum,2)
	                -- 不足一组船数量为红色
	                if self.shipTable[tankId][1]<self.troopNum then
	                	soldiersLbNum:setColor(G_ColorRed)
	                end

					local function showInfoHandler(hd,fn,idx)
	                    if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==false then
	                        if G_checkClickEnable()==false then
	                            do return end
	                        else
	                            base.setWaitTime=G_getCurDeviceMillTime()
	                        end
	                        PlayEffect(audioCfg.mouseClick)
	                        require "luascript/script/componet/tankInfoDialog"
	                        tankInfoDialog:create(nil, tankId, self.layerNum + 1)
	                    end
	                end
	                local tipItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfoHandler,nil,nil,nil)
	                local spScale=0.75/spriteScale
	                tipItem:setScale(spScale)
	                local tipMenu = CCMenu:createWithItem(tipItem)
	                tipMenu:setPosition(ccp(tipItem:getContentSize().width/2*spScale-3,sprite:getContentSize().height-tipItem:getContentSize().width/2*spScale))
	                tipMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	                sprite:addChild(tipMenu,5)

	                -- 如果刷新之前已经存储选中tag，那么刷新之后选中tag的舰船
	                if self.selectedTid and tankId==self.selectedTid then
			            selectBorderSp:setPosition(sprite:getPosition())
			            -- 舰队数量lable
			            local soldierCount=self.shipTable[tankId][1]-self.troopNum
			            if soldierCount<0 then
			            	self.selectedTid = nil
			            end
			            -- 设置剩余数量
			            soldiersLbNum:setString(soldierCount)
			            -- 设置选中效果
			            soldiersSelectedLbNum:setString(self.troopNum)
			            soldiersSelectedLbNum:setPosition(ccp(sprite:getPositionX(),sprite:getPositionY()-45))
			        	selectedBgSp:setPosition(ccp(sprite:getPositionX(),sprite:getPositionY()-45))	                
	                end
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
    local hd= LuaEventHandler:createHandler(callBack)
 	tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(bgWidth,bgHeight),nil)
    tableView:setTableViewTouchPriority((-(self.layerNum-1)*20-5))
    tableView:setPosition(0,0)
    tableView:setMaxDisToBottomOrTop(120)
    backSprie:addChild(tableView)

    if self.peakArenaBuff~=nil and self.selectedTid==nil then
    	if tableView then
	    	tableView:reloadData()
	    end
    end

    --确定
    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)    
        if self.selectedTid==nil then
        	if self.peakArenaBuff~=nil then
        		parentCallBack(self.selectedTid)
        	end
            self:close()
            do return end
        end
        parentCallBack(self.selectedTid)
        self:close()
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,getlocal("ok"),25)
    sureItem:setPosition(ccp(self.bgSize.width/2,55))
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(0,0))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(sureMenu)

    if self.peakArenaBuff~=nil then
    	self.upgradePercentLb = GetTTFLabelWrap(getlocal("peakArena_upgradePercent",{peakArenaVoApi:getUpgradePercentStr(self.selectedTid,self.peakArenaBuff)}),G_getLS(22,18),CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
		self.upgradePercentLb:setAnchorPoint(ccp(0.5,0))
		self.upgradePercentLb:setPosition(sureItem:getPositionX(),sureItem:getPositionY()+sureItem:getContentSize().height/2+15)
		self.bgLayer:addChild(self.upgradePercentLb,2)
    end
end

function tacLotterySelectFleetSDialog:dispose()
	self.keyTable = nil -- 舰队顺序table，里面只有key
    self.shipTable = nil -- 舰队数据table，里面是键值对
	self.troopNum = nil
	self.selectedTid = nil
end







