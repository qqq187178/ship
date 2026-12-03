-- 情感见证 互赠记录弹板
acQgjzSendLogSD=newSmallDialog:new()

function acQgjzSendLogSD:new(sendCallFunc, log1, log2)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.callBack = sendCallFunc
    nc.log1 = log1
    nc.log2 = log2

	return nc
end

function acQgjzSendLogSD:disposeOther()

end

function acQgjzSendLogSD:initContent()

    local vo=acQgjzVoApi:getAcVo()

    local wordVer = vo.appear
    if vo.appear and vo.appear > 1 then
        if vo.appear == 6 then
            wordVer = 5
        end
    end

    local tabArr = {vo.appear>1 and getlocal("ac_qgjz_lb23_v"..wordVer) or getlocal("ac_qgjz_lb23"), vo.appear>1 and getlocal("ac_qgjz_lb24_v"..wordVer) or getlocal("ac_qgjz_lb24")}
	-- 页签按钮
	self:initTabBtn(tabArr)

    -- 记录条数上限
    local lbMax = G_addLb(self.bgLayer, ccp(self.dialogWidth/2, 30), getlocal("activity_xinchunhongbao_repordMax",{10}), 18, {anchorCcp=ccp(0.5, 0),childNum=1,fColor=ccc3(244, 135, 57)})

    -- tv
    self.tvTb_send = self.log1

    local tvY = lbMax:getPositionY()+G_getH(lbMax)+10
    local tvH = self.dialogHeight - 105 - tvY
    local function callBack(...)
        return self:tvCallBack(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv_send=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH),nil)
    tv_send:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv_send:setMaxDisToBottomOrTop(120)
    tv_send:setPosition(0, tvY)
    self.bgLayer:addChild(tv_send)

    self.tv_send=tv_send

    if self.selectedTabIndex then
		self:tabClick(self.selectedTabIndex)
	else
		self:tabClick(1)
	end
end

function acQgjzSendLogSD:tvCallBack(handler,fn,idx,cel)
    local cellH = 145
    if fn=="numberOfCellsInTableView" then
        return #self.tvTb_send
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(self.dialogWidth,cellH)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local vo=acQgjzVoApi:getAcVo()
        local cfg=self.tvTb_send[idx+1]
        local bw = self.dialogWidth - 15
        local bh = cellH - 5


        local titleStr="ac_qgjz_lb25"
        local btnStr="ac_qgjz_lb6"
        if self.selectedTabIndex==2 then
            titleStr="ac_qgjz_lb26"
            btnStr="ac_qgjz_lb7"
        end
        local reward=vo.itemNeed
        local desc=getlocal(titleStr,{cfg[2]})
        local timeStr=G_getDataTimeStr(cfg[3])
        local fsize = G_getLS(20,16)
        
        local bgSprite=G_addScale9Sp(cell, ccp(self.dialogWidth/2, cellH), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(bw, bh), {anchorCcp=ccp(0.5, 1), childNum=1})
        local titleBg = G_addSp(bgSprite,ccp(0,G_getH(bgSprite)),"newUI_taskTitleBg.png",{anchorCcp=ccp(0,1), childNum=0})

        -- 描述
        local promptLb = G_addWrapLb(bgSprite, ccp(15, bh-18), desc, fsize, 300, {anchorCcp=ccp(0, 0.5), lbType="left", lbTypeV="center", childNum=2})
        -- 时间
        local timeLabel = G_addWrapLb(bgSprite, ccp(bw-15, promptLb:getPositionY()), timeStr, fsize, 200, {anchorCcp=ccp(1, 0.5), lbType="right", lbTypeV="center", childNum=2})
        -- 图标、数量
        local item1=FormatItem(vo.itemNeed)[1]
        item1.num=cfg[4]
        local icon = G_addItem(bgSprite, self.layerNum, ccp(20, 10), 80, item1, {anchorCcp = ccp(0, 0),isShowNum=true,touchNum=3,showFdj=true,layerNum=self.layerNum})

        -- 按钮
        local function aSendFun()
            if self.callBack then
                self.callBack(cfg[2],cfg[1])
            end
            self:close()
        end
        local aSendBtn = G_addBtn(bgSprite, self.layerNum, ccp(bw-87, 50), getlocal(btnStr), "newUI_btn5.png", "newUI_btn5.png", aSendFun, {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=4, scale=0.9, fsize=G_getLS(20, 18)/0.9})

        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end


function acQgjzSendLogSD:initTabBtn(tabArr)
	self.allTabs={}
	local tabBtn=CCMenu:create()
	local tabNum = SizeOfTable(tabArr)
	self.allTabNum = tabNum

    local btnW1=260
    local midW1=5
    local sx=G_getCenterSx(self.dialogWidth, btnW1, 2, midW1)
	local tabPosY = self.dialogHeight - 50
	for k,v in pairs(tabArr) do
		local btnX = sx + (k-1)*(btnW1 + midW1)
		local function tabClick()
			return self:tabClick(k)
		end
        local tabBtnItem = CCMenuItemImage:create("newUI_tab_gold_1.png","newUI_tab_gold_2.png","newUI_tab_gold_2.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5, 1))
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(ccp(sx + (k-1)*(btnW1 + midW1), tabPosY))
        tabBtn:addChild(tabBtnItem)
        self.allTabs[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,G_getLS(20,16),CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setTag(31)
        tabBtnItem:addChild(lb)

	end
	tabBtn:setTouchPriority(-(self.layerNum-1)*20-8)
	tabBtn:setPosition(ccp(0,0))
	self.bgLayer:addChild(tabBtn, 3)

end

function acQgjzSendLogSD:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
	for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    
    if self.tv_send then
        self.tvTb_send = self["log"..self.selectedTabIndex]
        self.tv_send:reloadData()
    end
end