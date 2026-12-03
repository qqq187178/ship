chatLookSmallDialog=smallDialog:new()

function chatLookSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.layerNum = nil

    self.selectedTabIndex = G_lastChatLookTabIdx  --当前选中的tab
    self.oldSelectedTabIndex = 0  --上一次选中的tab

    self.tabArr = nil -- 页签文字table
    self.allTabs = {} --所有的页签按钮
    --self.allTabsObj = {} --所有页签的对象table
    self.allTabsLayer = {} --所有页签的layer

    self.tabTv = nil --页签的tableview
    self.tabBtn = nil --所有页签按钮的menu

    self.tabCount = 0 -- 页签的数量
    self.tabCellWidth = 145 -- 一个页签的宽度
    self.tvPointX = 0 -- 页签tableview的位置

	return nc
end

function chatLookSmallDialog:init(layerNum,callBack,tabTb)
    self.isTouch=false
    self.isUseAmi=false

    self.layerNum = layerNum
    self.tabArr = tabTb
    self.tabCount = #tabTb
    self.dialogLayer=CCLayer:create()
    -- 背影遮挡层
    local function touchHandler()
    	PlayEffect(audioCfg.mouseClick)
        self:close()
    end

    local function nilHandler()
    end
    local capInSet = CCRect(90, 100, 5, 5)
    -- 表情背景面板的边框
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("chat_look_border.png",capInSet,nilHandler)
    self.bgSize=CCSizeMake(G_VisibleSizeWidth-25,354)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setAnchorPoint(ccp(0.5,0))
    self.bgLayer:setPosition(ccp(self.dialogLayer:getContentSize().width/2,80))
    self.dialogLayer:addChild(self.bgLayer,2)

    local capInSet1 = CCRect(25, 25, 5, 5)
    -- 将背景面板填充
    local backImage = LuaCCScale9Sprite:createWithSpriteFrameName("chat_look_panel.png",capInSet1,nilHandler)
    backImage:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,340))
    backImage:setTouchPriority(-(layerNum-1)*20-2)
    backImage:setIsSallow(true)
    backImage:setOpacity(220)
    backImage:setAnchorPoint(ccp(0.5,0.5))
    backImage:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2))
    self.bgLayer:addChild(backImage,-1)

    -- 左侧遮挡条
    local maskLeftSp = CCSprite:createWithSpriteFrameName("chat_look_mask.png")
    maskLeftSp:setAnchorPoint(ccp(0,0))
    maskLeftSp:setPosition(ccp(-12,-0.5))
    self.bgLayer:addChild(maskLeftSp,4)

    -- 左侧遮挡条
    local maskLeftSp = CCSprite:createWithSpriteFrameName("chat_look_mask.png")
    maskLeftSp:setFlipX(true)
    maskLeftSp:setAnchorPoint(ccp(1,0))
    maskLeftSp:setPosition(ccp(backImage:getContentSize().width+27,-0.5))
    self.bgLayer:addChild(maskLeftSp,4)

    self:show()

    local blackBgHeight = 445
    -- 遮挡翻页，触发关闭面板事件
    local touchDialogBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchHandler)
    touchDialogBg1:setTouchPriority(-(layerNum)*20-8)
    touchDialogBg1:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-blackBgHeight))
    touchDialogBg1:setOpacity(0)
    touchDialogBg1:setAnchorPoint(ccp(0.5,0))
    touchDialogBg1:setPosition(ccp(G_VisibleSizeWidth/2,blackBgHeight))
    self.dialogLayer:addChild(touchDialogBg1,1)

    blackBgHeight = 360
    -- 遮挡翻页2，防止滑动页签会触发关闭面板
    local touchDialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilHandler)
    touchDialogBg2:setTouchPriority(-(layerNum)*20-8)
    touchDialogBg2:setContentSize(CCSizeMake(G_VisibleSizeWidth,85))
    touchDialogBg2:setOpacity(0)
    touchDialogBg2:setAnchorPoint(ccp(0.5,0))
    touchDialogBg2:setPosition(ccp(G_VisibleSizeWidth/2,blackBgHeight))
    self.dialogLayer:addChild(touchDialogBg2,1)

    -- 遮挡面板下方区域,点击关闭表情面板
    local touchDialogBg3 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchHandler)
    touchDialogBg3:setTouchPriority(-(layerNum)*20-8)
    touchDialogBg3:setContentSize(CCSizeMake(G_VisibleSizeWidth,90))
    touchDialogBg3:setOpacity(0)
    touchDialogBg3:setAnchorPoint(ccp(0.5,0))
    touchDialogBg3:setPosition(ccp(G_VisibleSizeWidth/2,0))
    self.dialogLayer:addChild(touchDialogBg3,1)

    -- 添加页签滑动
    if self.tabArr~=nil then
        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd= LuaEventHandler:createHandler(callBack)
        local tableWidth = 150*(#self.tabArr)+30
        tableWidth = tableWidth > G_VisibleSizeWidth and G_VisibleSizeWidth or G_VisibleSizeWidth
        self.tabTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(tableWidth,60),nil)
        self.tabTv:setTableViewTouchPriority(-(self.layerNum)*20-10)
        self.tabTv:setAnchorPoint(ccp(0,0))
        self.tabTv:setPosition(ccp(10,self.bgLayer:getContentSize().height-64))
        self.bgLayer:addChild(self.tabTv,3)
        self.tabTv:setMaxDisToBottomOrTop(20)
    end
    
    -- 初始化所有layer
    self:initTabLayer(tabTb,callBack)
    -- 调整页签位置
    self:resetTabelViewPoint()
    -- 处理特殊需求
    self:doUserHandler()

    return self.dialogLayer

end

-- 获取tabelView需要位移的偏量  idx: 需要显示的页签index
function chatLookSmallDialog:getNeedRecordPoint(idx)
    local recordPoint = nil
    if self.tabTv~=nil then
        recordPoint = self.tabTv:getRecordPoint()
        -- 需要显示的位置
        recordPoint.x = idx*(-1)*self.tabCellWidth
        -- 屏幕内可显示的页签数量 向下取整
        local visibleCount = math.floor(G_VisibleSizeWidth/self.tabCellWidth)
        -- 如果页签数量没超过显示数量，则不移动光标
        if self.tabCount<=visibleCount then
            recordPoint.x = 0
            return recordPoint
        end
        -- tableview显示的宽度
        local tvViewWidth = self.tvPointX-(visibleCount*self.tabCellWidth)

        -- 需要跳到最后一个cell，算出正好能显示最后一个cell的位置
        if recordPoint.x==((-1)*(self.tabCount-1)*self.tabCellWidth) then
            -- 最后减去的半个cell长度  是最后一行用于占位置的空cell
            recordPoint.x = (-1)*(self.tabCount-visibleCount)*self.tabCellWidth
        -- 需要跳到起始cell的位置，则跳到起始位置
        elseif recordPoint.x==0 then
            recordPoint.x = 0
        else
            -- 如果当前需要显示的位置，在可视范围内，则不需要位移
            if recordPoint.x>tvViewWidth and recordPoint.x<=self.tvPointX then
                recordPoint.x = self.tvPointX
            -- 如果需要向后移动，则减去一个cell的长度
            elseif recordPoint.x<=tvViewWidth then
                recordPoint.x = self.tvPointX - self.tabCellWidth
            -- 如果需要向前移动，则加上一个cell的长度
            elseif recordPoint.x>self.tvPointX then
                recordPoint.x = self.tvPointX + self.tabCellWidth
            end
        end
    end
    return recordPoint
end

-- 调整页签的tableview光标位置
function chatLookSmallDialog:resetTabelViewPoint()
    -- 初始化面板后，需要调整页签tableview的光标位置
    local viewPoint = self:getNeedRecordPoint(self.selectedTabIndex)
    if viewPoint~=nil then
        self.tabTv:recoverToRecordPoint(viewPoint)
        self.tvPointX = viewPoint.x
    end
end

-- 初始化一个页签的layer
function chatLookSmallDialog:initTabLayer(tabTb,callBack)

    -- tabTb其实index是1 而selectTabIndex的起始为0
    for k,v in pairs(tabTb) do
        local tabLayer = CCLayer:create()
        tabLayer:setContentSize(self.bgSize)
        if k==(self.selectedTabIndex+1) then
            self:tabClickColor(self.selectedTabIndex)
            tabLayer:setVisible(true)
            tabLayer:setPosition(ccp(0,0))
        else
            tabLayer:setVisible(false)
            tabLayer:setPosition(ccp(99999,0))
        end
        self.bgLayer:addChild(tabLayer)
        self.allTabsLayer[k] = tabLayer
        -- 起始index
        -- 获取聊天表情配置
        local chatLookVipCfg = chatVoApi:getChatLookCfg()
        if chatLookVipCfg[k]~=nil then
            if k == 4 then
                self:addChatLookTV(tabLayer,k,chatLookVipCfg[k],callBack)
            else
                self:addChatLookSprite(tabLayer,k,chatLookVipCfg[k],callBack)
            end
        end
    end

    -- 滑动之后触发页签点击
    local function onPage(topage)
        -- topage从1开始，但是tv从0开始
        topage = topage-1
        local recordPoint = self:getNeedRecordPoint(topage)
        self.tabTv:recoverToRecordPoint(recordPoint)
        self.tvPointX = recordPoint.x
        -- 点击页签，显示layer
        self:tabClick(topage)
        -- 点亮页签
        self:tabClickColor(topage)
    end
    -- 分页滑动
    require "luascript/script/componet/pageDialog"
    self.pageLayer=pageDialog:new()
    local page=self.selectedTabIndex+1
    local isShowBg=false
    local isShowPageBtn=false
    self.pageLayer:create("panelItemBg.png",self.bgSize,CCRect(20, 20, 10, 10),self.bgLayer,ccp(0,0),self.layerNum+1,page,self.allTabsLayer,isShowBg,isShowPageBtn,onPage,nil,nil)
end

function chatLookSmallDialog:addChatLookTV(parent,emojiType,chatCfg,callBack)
    local width = parent:getContentSize().width
	local height = parent:getContentSize().height
    local widthCount = chatCfg.rNum
    local lookNum = chatCfg.idxRange[2] - chatCfg.idxRange[1] + 1


    local tvY = 20
    local tvH = height - 80 - tvY

    local cellH = (chatCfg.touchSize+3)*math.ceil(lookNum/widthCount)

    local len=1
    local function callFun(cell,idx,cellH)
        cell:setContentSize(CCSizeMake(width, cellH))
        self:addChatLookSprite(cell,emojiType,chatCfg,callBack,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(parent, ccp(0,tvY), self.layerNum, CCSizeMake(width, tvH), callFun, callFun2, cellH, len, {childNum=1,touchNum=11})

end

-- 添加表情精灵
function chatLookSmallDialog:addChatLookSprite(parent,emojiType,chatCfg,callBack,y)
	
	local widthCount = chatCfg.rNum
	local heightCount = math.ceil((chatCfg.idxRange[2] - chatCfg.idxRange[1] + 1) / widthCount)
	local width = parent:getContentSize().width
	local height = parent:getContentSize().height

    local beginY = height - 80
    if y then
        beginY = y
    end

	for k=1,(chatCfg.idxRange[2] - chatCfg.idxRange[1] + 1) do 

		local x = (width/widthCount)/2 + (width/widthCount)*((k-1)%widthCount)
		local y = beginY - (chatCfg.touchSize+3)*(math.floor((k-1)/(widthCount))+0.5)

        local lookSp
        local lookSp1
        local function clickFunc(handler,object,tag)
            PlayEffect(audioCfg.mouseClick)
            -- 检查当前vip等级是否符合需求
            local emojIdx = chatCfg.idxRange[1]-1+k
            local useFlag = chatVoApi:checkEmojiUnlockState(emojIdx)
            if useFlag==false then
                if chatCfg.unlockType[1] == 1 then
                    -- 使用此表情的vip等级
                    local needVipLevel = G_getVipLevelForLook(tag)
                    -- 如果没权限，则提示充值
                    local function jumpGemDlg()
                        self:close()
                        vipVoApi:showRechargeDialog(self.layerNum+1)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),jumpGemDlg,getlocal("dialog_title_prompt"),getlocal("chat_look_permission_not",{"",needVipLevel}),nil,self.layerNum+2,nil,nil,nil,getlocal("recharge"))
                elseif chatCfg.unlockType[1] == 2 then
                    local function cb()
                        
                    end
                    self:onClickEmoji((chatCfg.idxRange[1]-1+k),lookSp,cb)
                end
            else
                if lookSp then
                    lookSp:stopAllActions()
                    local lookScale = chatCfg.touchSize/lookSp:getContentSize().width
                    local scale1 = CCScaleTo:create(0.1,lookScale,lookScale)
                    lookScale = chatCfg.size/lookSp:getContentSize().width
                    local scale2 = CCScaleTo:create(0.08,lookScale,lookScale)
                    local seq = CCSequence:createWithTwoActions(scale1,scale2)
                    lookSp:runAction(seq)
                    if chatCfg.sendType == 1 then
                        callBack[chatCfg.sendType](handler,object,tag)
                    else
                        local function cb()
                            callBack[chatCfg.sendType](handler,object,tag)
                        end
                        self:onClickEmoji((chatCfg.idxRange[1]-1+k),lookSp,cb)
                    end
                end
            end
        end
        local function nilFun( ... )
            -- body
        end 

		lookSp = LuaCCSprite:createWithSpriteFrameName("chat_look_"..(chatCfg.idxRange[1]-1+k)..".png",nilFun)
        if lookSp~=nil then
    		local lookScale = chatCfg.size/lookSp:getContentSize().width
            lookSp:setScale(lookScale)
    		lookSp:setAnchorPoint(ccp(0.5,0.5))
    		lookSp:setPosition(ccp(x,y))
    		lookSp:setTag(chatCfg.idxRange[1]-1+k)
    		lookSp:setTouchPriority(-(self.layerNum-1)*20-3)
    		parent:addChild(lookSp,2)
        end

        lookSp1 = LuaCCSprite:createWithSpriteFrameName("chat_look_"..(chatCfg.idxRange[1]-1+k)..".png",clickFunc)
        if lookSp1~=nil then
            local lookScale = chatCfg.touchSize/lookSp1:getContentSize().width
            lookSp1:setScale(lookScale)
            lookSp1:setAnchorPoint(ccp(0.5,0.5))
            lookSp1:setPosition(ccp(x,y))
            lookSp1:setTag(chatCfg.idxRange[1]-1+k)
            lookSp1:setTouchPriority(-(self.layerNum-1)*20-3)
            parent:addChild(lookSp1,1)
            lookSp1:setVisible(false)
        end

	end

end

function chatLookSmallDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return (#self.tabArr+1)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(self.tabCellWidth,60)
        if idx==(#self.tabArr) then
            tmpSize = CCSizeMake(60,60)
        end
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        if idx==(#self.tabArr) then
            return cell
        end
        local tabBtnItem = CCMenuItemImage:create("chat_look_tab.png", "chat_look_tab_Down.png","chat_look_tab_Down.png")
        -- 触摸方法
        local function tabClick(idx)
            if self.tabTv:getScrollEnable()==true and self.tabTv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                self.oldSelectedTabIndex=self.selectedTabIndex
                local recordPoint=self.tabTv:getRecordPoint()
                self.tabTv:reloadData()
                self.tabTv:recoverToRecordPoint(recordPoint)
                self.tvPointX = recordPoint.x
                if self.pageLayer~=nil then
                    self.pageLayer.page = idx+1
                end
                self:tabClickColor(idx)
                return self:tabClick(idx)
            end
        end
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setTag(idx)
        tabBtnItem:setPosition(ccp(0,0))
        local tabBtn=CCMenu:createWithItem(tabBtnItem)
        tabBtn:setTouchPriority(-(self.layerNum)*20-9)
        tabBtn:setAnchorPoint(ccp(0.5,0.5));
        tabBtn:setPosition(ccp(self.tabCellWidth/2+2,25))
        cell:addChild(tabBtn,1)
        -- 存储tab的按钮item
        self.allTabs[idx+1]=tabBtnItem

        local fontSize = 25
        if G_getCurChoseLanguage()=="fr" then
            fontSize = 20
        elseif G_getCurChoseLanguage()=="de" then
            fontSize = 22
        elseif G_getCurChoseLanguage()=="en" then
            fontSize = 22
        end
        local lb=GetTTFLabelWrap(self.tabArr[idx+1],fontSize,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        tabBtnItem:addChild(lb,1)
        lb:setTag(31)
        if k~=1 then
            lb:setColor(G_TabLBColorGreen)
        end
       
        -- local numHeight=25
        -- local iconWidth=36
        -- local iconHeight=36
        -- local newsNumLabel = GetTTFLabel("0",numHeight)
        -- newsNumLabel:setPosition(ccp(newsNumLabel:getContentSize().width/2+5,iconHeight/2))
        -- newsNumLabel:setTag(11)
        -- --newsNumLabel:setColor(G_ColorRed) 
        -- local capInSet = CCRect(17, 17, 1, 1)
        -- local function touchClick()
        -- end
        -- local newsIcon =LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",capInSet,touchClick)
        -- if newsNumLabel:getContentSize().width+10>iconWidth then
        --     iconWidth=newsNumLabel:getContentSize().width+10
        -- end
        -- newsIcon:setContentSize(CCSizeMake(iconWidth,iconHeight))
        -- newsIcon:ignoreAnchorPointForPosition(false)
        -- newsIcon:setAnchorPoint(CCPointMake(1,0.5))
        -- newsIcon:setPosition(ccp(tabBtnItem:getContentSize().width,tabBtnItem:getContentSize().height-15))
        -- newsIcon:addChild(newsNumLabel,1)
        -- newsIcon:setTag(10)
        -- newsIcon:setVisible(false)
        -- tabBtnItem:addChild(newsIcon)
       
        -- local tipSp = CCSprite:createWithSpriteFrameName("IconTip.png");
        -- tipSp:setAnchorPoint(CCPointMake(1,0.5))
        -- tipSp:setPosition(ccp(tabBtnItem:getContentSize().width,tabBtnItem:getContentSize().height-15));
        -- tipSp:setTag(101)
        -- tipSp:setVisible(false)
        -- tabBtnItem:addChild(tipSp)
        
        local lockSp=CCSprite:createWithSpriteFrameName("LockIcon.png")
        lockSp:setAnchorPoint(CCPointMake(0,0.5))
        lockSp:setPosition(ccp(9,tabBtnItem:getContentSize().height/2))
        lockSp:setScale(0.4)
        tabBtnItem:addChild(lockSp,3)
        lockSp:setTag(30)
        lockSp:setVisible(false)

        return cell
    elseif fn=="ccTouchBegan" then
           self.isMoved=false
           return true
    elseif fn=="ccTouchMoved" then
           self.isMoved=true
    elseif fn=="ccTouchEnded"  then
           
    elseif fn=="ccScrollEnable" then
        if newGuidMgr:isNewGuiding()==true then
            return 0
        else
            return 1
        end
    end
end

function chatLookSmallDialog:tabClickColor(idx)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(G_ColorWhite)

         else
            v:setEnabled(true)
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(G_TabLBColorGreen)
         end
    end
end

-- 设置页签锁定状态
function chatLookSmallDialog:setLockVisibleByIdx(isVisible,idx)
    if self==nil or idx==4 then
        do
            return
        end
    end
    local tabBtnItem = self.allTabs[idx]
    if tabBtnItem:getChildByTag(30)~=nil then
        tabBtnItem:getChildByTag(30):setVisible(isVisible)
    end
end

--用户处理特殊需求
function chatLookSmallDialog:doUserHandler()

    local chatLookVipCfg = chatVoApi:getChatLookCfg()
    -- 判断是否显示页签锁头
    for k,v in pairs(self.allTabs) do
        if chatVoApi:checkEmojiUnlockState(nil,k) == false then
            self:setLockVisibleByIdx(true,k)
        end
    end
end

--点击tab页签 idx:索引
function chatLookSmallDialog:tabClick(idx)

    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            G_lastChatLookTabIdx=idx
            self:doUserHandler()
         else
            v:setEnabled(true)
         end

    end

    if self.selectedTabIndex~=nil and self.allTabsLayer~=nil then

        for k,v in pairs(self.allTabsLayer) do
            if (self.selectedTabIndex+1)==k then
                v:setVisible(true)
                v:setPosition(ccp(0,0))
            else
                v:setVisible(false)
                v:setPosition(ccp(99999,0))
            end
        end

    end

end



function chatLookSmallDialog:dispose()
    self.layerNum = nil

    self.selectedTabIndex = 0  --当前选中的tab
    self.oldSelectedTabIndex = 0  --上一次选中的tab

    self.tabArr = nil -- 页签文字table
    self.allTabs = nil --所有的页签按钮

    self.allTabsLayer = nil --所有页签的layer

    self.tabTv = nil --页签的tableview
    self.tabBtn = nil --所有页签按钮的menu

    self.tabCount = 0
    self.tabCellWidth = 150
end

--点击了动态标题 
function chatLookSmallDialog:onClickEmoji(emojiIdx,emojiSp,callBack)
    local btnParent = emojiSp:getParent()
    self:removeSendPopBubble()
    self:createEmojiBubble(emojiIdx,btnParent, ccp(G_getPx(emojiSp), G_getPy(emojiSp)),callBack)
	
end

function chatLookSmallDialog:removeSendPopBubble()
	if self.bgLayer then
		local popSp = self.bgLayer:getChildByTag(1113)
		if popSp then
			popSp:removeFromParentAndCleanup(true)
		end
	end
end

--创建发送按钮
function chatLookSmallDialog:createEmojiBubble(emojiIdx,btnParent, btnPos,callBack)
	local wPos = btnParent:convertToWorldSpace(btnPos)
	local nPos = self.bgLayer:convertToNodeSpace(wPos)
	local pos = nil
	local isUnlock = nil 
	local size = CCSizeMake(150, 190)
	local arrPos = ccp(40 , -1)
    pos = ccp(nPos.x + 65 , nPos.y + 35)
    local emojiType = chatVoApi:getEmojiType(emojiIdx)
    isUnlock = chatVoApi:checkEmojiUnlockState(emojiIdx)
    local emojiCfg = chatVoApi:getChatLookCfg()[emojiType]

    if not isUnlock then
        size = CCSizeMake(220, G_getLS(80, 120))
    end
    --之后如果新表情一行超过4个，需要处理一下弹出面板的展示位置
    pos.x = math.min(G_SW - size.width/2 - 20, pos.x) 

	local buSp = G_addScale9Sp( self.bgLayer, pos, "chatEmoji_roverviewBg.png",CCRect(45, 45, 2, 2), size, 
                                        {zorder = 3, anchorCcp=ccp(0.5, 0) ,childNum=8})
	G_addSp(buSp, arrPos, "chatEmoji_arrow.png", {anchorCcp = ccp(0.5, 1)})
	buSp:setTag(1113)

	local layerNum = self.layerNum + 1
	if isUnlock then
		local function sendFunc()
			callBack()
            self:removeSendPopBubble()
		end

		--发送按钮
		local sendSp, menu = G_createBotton(buSp, ccp(G_getW(buSp) * 0.5, 17), {getlocal("write_email_send"), G_getLS(20, 14)}, "chatEmoji_btn1.png", "chatEmoji_btn2.png", "chatEmoji_btn2.png", sendFunc,
		 				1, -(layerNum - 0) * 20 - 11, nil, nil , ccp(0.5, 0))
		--表情
	    local emojiIconBg = G_addSp(buSp, ccp(G_getW(buSp) * 0.5,G_getPy(menu) + G_getH(sendSp) + 2), "chatEmoji_bg.png", {anchorCcp = ccp(0.5, 0)})
        emojiIconBg:setScale( (G_getW(buSp) - 10) / G_getW(emojiIconBg))
        local emojiIcon = LuaCCSprite:createWithSpriteFrameName("chat_look_"..emojiIdx..".png",function ()end)
        emojiIcon:setAnchorPoint(ccp(0.5, 0))
        emojiIcon:setPosition( G_getW(emojiIconBg)/ 2, -10)
        emojiIconBg:addChild(emojiIcon)
	else
		local tipStr
        if emojiCfg.unlockType[1] == 2 then
            local needIid = armyUniformVoApi:getLookUnlockNeedIid(emojiIdx)

            local imageName = getlocal("aumName_"..needIid)
            local cfg = armyUniformCfg.imageList[needIid]
            if cfg and cfg.unlockProp then
                local propTb = FormatItem(cfg.unlockProp,nil,true)
                if propTb and propTb[1] then
                    imageName = propTb[1].name
                end
            end
            tipStr = getlocal("chat_unlockTips_type2",{imageName})
        end
        local lb = G_addWrapLb(buSp, ccp( G_getW(buSp) * 0.5, G_getH(buSp) * 0.5 ), tipStr, G_getLS(20, 18), 200, {anchorCcp = ccp(0.5, 0.5), lbType = "center", lbTypeV = "center"})	
	end

    G_addScale9Sp(buSp, ccp( 0, 0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake( G_VisibleSizeWidth * 2, G_VisibleSizeHeight * 2), 
    		{ layerNum = layerNum+1, touchNum = 5, opacity = 0, anchorCcp=ccp(0.5, 0.5), callFun = function()
					if not G_checkClickEnable() then
						do return end
					else
						base.setWaitTime = G_getCurDeviceMillTime()
					end
					PlayEffect(audioCfg.mouseClick)
	    			self:removeSendPopBubble() --取消选中
	    			-- self:removeSelectSp()
    		end} )
end