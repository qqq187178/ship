aDSelectMiniMap=smallDialog:new()
-- 军团领地小地图筛选面板

function aDSelectMiniMap:new(callBack)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.dialogHeight=500
	nc.dialogWidth=550

	nc.callBack = callBack

	nc.allCount = 180 -- 最多显示180个数据
	nc.onePageNum = 30 -- 每30个数据为一组
	nc.showTv = nil

	return nc
end

function aDSelectMiniMap:init(layerNum)
	self.layerNum=layerNum

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(133,75,1,1),function()end)
	self.dialogLayer=CCLayer:create()

	local size=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgLayer=dialogBg
	self.bgLayer:setContentSize(size)
	self:show()
	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:addChild(self.bgLayer,2);
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-2)
	self.dialogLayer:setBSwallowsTouches(true);

	local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
	closeBtnItem:setAnchorPoint(ccp(1,1))
	closeBtnItem:setPosition(size.width,size.height)
		 
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(0,0))
	dialogBg:addChild(self.closeBtn)
	
    local titleSize=25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        titleSize=22
    end
	local titleLb=GetTTFLabel(getlocal("allianceDomain_mini_map_title"),titleSize)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(size.width/2,size.height-24))
	dialogBg:addChild(titleLb)

	--遮罩层
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:addChild(touchDialogBg,1)

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(ccp(0,0))

	local showTv
	local function callBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
	        return self.allCount/self.onePageNum
	    elseif fn=="tableCellSizeForIndex" then
	        return CCSizeMake(size.width-30,100)
	    elseif fn=="tableCellAtIndex" then
	        local cell=CCTableViewCell:new()
	        cell:autorelease()

	        local cellWidth = size.width-30
	        local cellHeight = 100

	        local startIdx = math.floor(self.onePageNum*idx)+1
	        local endIdx = math.floor(self.onePageNum*(idx+1))

	        local function cellClick(hd,fn,idx)
	        	if showTv:getScrollEnable()==true and showTv:getIsScrolled()==false then
	                if G_checkClickEnable()==false then
	                    do return end
	                else
	                    base.setWaitTime=G_getCurDeviceMillTime()
	                end
	                PlayEffect(audioCfg.mouseClick)
	                local function getMapDataHandler()
        				local selectCallBack = self.callBack
		                self:close()
		                selectCallBack(startIdx,endIdx)
				    end
				    allianceDomainVoApi:requestMiniMap(getMapDataHandler,startIdx,endIdx)
	            end
		    end
		    local backSprie =LuaCCSprite:createWithSpriteFrameName("newUI_task_item_bg.png",cellClick)
		    backSprie:setAnchorPoint(ccp(0.5,0.5))
		    backSprie:setTag(1000+idx)
		    backSprie:setIsSallow(false)
		    backSprie:setScaleX(cellWidth/backSprie:getContentSize().width)
		    backSprie:setScaleY((cellHeight-6)/backSprie:getContentSize().height)
		    backSprie:setTouchPriority(-(self.layerNum-1)*20-4)
			backSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
		    cell:addChild(backSprie,1)

		    local indexLb = GetTTFLabel(getlocal("allianceDomain_mini_map_index",{startIdx,endIdx}),25)
		    indexLb:setAnchorPoint(ccp(0.5,0.5))
		    indexLb:setPosition(ccp(cellWidth/2,cellHeight/2))
		    indexLb:setColor(ccc3(101,227,254))
		    cell:addChild(indexLb,2)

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
    showTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(size.width-30,size.height-60),nil)
	showTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
	showTv:setAnchorPoint(ccp(0,0))
	showTv:setPosition(ccp(15,5))
    dialogBg:addChild(showTv)
	showTv:setMaxDisToBottomOrTop(120)
end
