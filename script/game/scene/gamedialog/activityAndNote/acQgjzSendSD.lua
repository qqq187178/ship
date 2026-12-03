-- 情感见证 选择赠送弹板
acQgjzSendSD=newSmallDialog:new()

function acQgjzSendSD:new(callBack)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.callBack = callBack
    nc.curSelectName=nil
    nc.sendIdx=0

	return nc
end

function acQgjzSendSD:disposeOther()

end

function acQgjzSendSD:initContent()
    self.teamTb, self.friendTb=acQgjzVoApi:getSendList()
    self.tvTb_send = self.teamTb
    local vo=acQgjzVoApi:getAcVo()
    self.selectMax = vo.rose

    local vo=acQgjzVoApi:getAcVo()

    local wordVer = vo.appear
    if vo.appear and vo.appear > 1 then
        if vo.appear == 6 then
            wordVer = 5
        end
    end

    local tabArr = {getlocal("ac_qgjz_lb17"), getlocal("ac_qgjz_lb18")}
	-- 页签按钮
	self:initTabBtn(tabArr)

    self:addSlider()

    -- tv
    local tvY = 265
    local tvH = self.dialogHeight - 105 - tvY
    local function callBack(...)
        return self:tvCallBack(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv_send=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH),nil)
    tv_send:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv_send:setMaxDisToBottomOrTop(120)
    tv_send:setPosition(0, tvY)
    self.bgLayer:addChild(tv_send)

    self.tv_send=tv_send

    if self.selectedTabIndex then
		self:tabClick(self.selectedTabIndex)
	else
		self:tabClick(1)
	end

    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY+tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=5})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=5})
end

function acQgjzSendSD:addSlider()
    local sliderBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, 15), "newUI_bkg6.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-15, 250), {anchorCcp=ccp(0.5, 0), childNum=0})
    -- 滑动条
    self.selectMin = 1
    local sliderX, sliderY = self.dialogWidth/2, 172
    local selectNum = 0

    local function sliderTouch(handler,object)
        if self.slider then
            selectNum = math.floor(self.slider:getValue())
            if self.lbNum then
                self.lbNum:setString(math.floor(self.slider:getValue()).."/"..self.selectMax)
            end
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("newUI_proBkg2.png")
    local spPr = CCSprite:createWithSpriteFrameName("newUI_pro2.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-6)
    slider:setIsSallow(true)
    slider:setMinimumValue(self.selectMin)
    self.slider=slider

    slider:setMaximumValue(self.selectMax)
    slider:setAnchorPoint(ccp(0.5, 0.5))
    slider:setPosition(sliderX, sliderY)
    slider:setTag(99)
    self.bgLayer:addChild(slider,2)
  
    local function touchAdd()
        if (self.slider:getValue()+1) <= self.selectMax then
            self.slider:setValue(slider:getValue()+1)
        end
    end

    local function touchMinus()
        if (self.slider:getValue()-1) >= self.selectMin then
            self.slider:setValue(slider:getValue()-1)
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setAnchorPoint(ccp(0.5,0.5))
    addSp:setPosition(self.dialogWidth-80, sliderY)
    self.bgLayer:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum-1)*20-6)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setAnchorPoint(ccp(0.5,0.5))
    minusSp:setPosition(80,addSp:getPositionY())
    self.bgLayer:addChild(minusSp,5)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-6)

    slider:setValue(self.selectMin)

    local function resetSliderValue(valueNum)
    end

    local function touchNumBg(object,name,tag)
    end

    local numBg = G_addSp(self.bgLayer,ccp(sliderX, sliderY + 47),"newUI_numBkg.png",{anchorCcp=ccp(0.5,0.5), childNum=3, noTouch=true})

    self.lbNum=G_addLb(numBg, getCenterPoint(numBg), math.floor(self.slider:getValue()).."/"..self.selectMax, 18, {anchorCcp=ccp(0.5,0.5),childNum=1})

    -- 被赠送人名字
    local sendName = ""
    if self.curSelectName==nil then
        if self.tvTb_send and self.tvTb_send[1] then
            sendName=self.tvTb_send[1].name
        end
    end
    self.curSelectName = sendName

    local nameSr = getlocal("ac_qgjz_lb20",{self.curSelectName})
    self.selLb = G_addLb(self.bgLayer, ccp(sliderX, sliderY-60), nameSr, G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5),childNum=3,fColor=ccc3(249, 169, 98)})

    -- 确定按钮
    local function btnHandler(tag, obj)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if selectNum <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_siren_shoRd_lb12"),28)
            do return end
        end

        if self.callBack then
            if self.tvTb_send[self.sendIdx+1] then
                local sendUid=self.tvTb_send[self.sendIdx+1].uid
                local sendName=self.tvTb_send[self.sendIdx+1].name
                self.callBack(sendName,sendUid,selectNum)
                self:close()
            else
                G_showTipsDialog(getlocal("ac_qgjz_lb33"))
            end
        end
    end

    local btnY = 60
    local btnConfirm = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, btnY), getlocal("ac_qgjz_lb19"), "newUI_btn5.png", "newUI_btn5.png", btnHandler, {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=6})
end

function acQgjzSendSD:tvCallBack(handler,fn,idx,cel)
    local cellH = 70
    if fn=="numberOfCellsInTableView" then
        return #self.tvTb_send
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(self.dialogWidth,cellH)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bw = self.dialogWidth - 15
        local bh = cellH - 5

        local cfg=self.tvTb_send[idx+1]        
        local bkgName="newUI_bkg6.png"


        local function cellClick()
            self.sendIdx=idx
            local selCfg=self.tvTb_send[self.sendIdx+1]
            self.selLb:setString(getlocal("ac_qgjz_lb20",{selCfg.name or selCfg.nickname}))
            self.curSelectName=selCfg.name or selCfg.nickname

            local recordPoint=self.tv_send:getRecordPoint()
            self.tv_send:reloadData()
            self.tv_send:recoverToRecordPoint(recordPoint)
        end

        local fsize = G_getLS(20,16)
        
        local bgSprite=G_addScale9Sp(cell, ccp(self.dialogWidth/2, cellH), bkgName, CCRect(14,14,1,1), CCSizeMake(bw, bh), {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=3, layerNum=self.layerNum, callFun=cellClick})
        
        -- 名字
        local nameLb = G_addWrapLb(bgSprite, ccp(15, bh/2), cfg.name or cfg.nickname, fsize, 300, {anchorCcp=ccp(0, 0.5), lbType="left", lbTypeV="center", childNum=2})
        -- 等级
        local lvLb = G_addWrapLb(bgSprite, ccp(bw-15, nameLb:getPositionY()), G_LV()..cfg.level, fsize, 200, {anchorCcp=ccp(1, 0.5), lbType="right", lbTypeV="center", childNum=2})
        -- 当前选中的标识
        
        if self.sendIdx==idx then -- 当前选中的
            G_addScale9Sp(bgSprite, getCenterPoint(bgSprite), "newUI_select3.png", CCRect(45,15,1,59), CCSizeMake(G_getW(bgSprite)+10, G_getH(bgSprite)+10), {anchorCcp=ccp(0.5, 0.5), childNum=1})
        end

        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end


function acQgjzSendSD:initTabBtn(tabArr)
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

function acQgjzSendSD:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
	for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self.sendIdx=0
    local uname = ""
    if self.tv_send then
        self.tvTb_send = self.selectedTabIndex == 1 and self.teamTb or self.friendTb

        local selCfg=self.tvTb_send[self.sendIdx+1]
        if selCfg then
            uname = selCfg.name or selCfg.nickname
        end
        self.tv_send:reloadData()
    end
    if self.selLb and G_isNull(self.selLb) == false then
        self.selLb:setString(getlocal("ac_qgjz_lb20",{uname}))
    end
    self.curSelectName=uname
end