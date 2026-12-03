showSelRSD=newSmallDialog:new()

function showSelRSD:new(callFunc)
	local nc={
        callFunc = callFunc,
    }
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function showSelRSD:disposeOther()

end

function showSelRSD:initContent()
    local vo = acXpgglVoApi:getAcVo()
    local acCfg = acXpgglVoApi:getCfg()

    for k, v in pairs(acCfg.activeprop) do
        if v.pooltype == 2 then
            self.itemList = FormatItem(acCfg[v.pool],nil,true)
        end
    end

    local function close()
        self:closeNew()
    end
    local uBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    uBg:setContentSize(CCSizeMake(G_SW,G_SH))
    uBg:setAnchorPoint(ccp(0.5, 0))
    uBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight))
    uBg:setTouchPriority(-(self.layerNum-1)*20-8)
    uBg:setOpacity(0)
    self.bgLayer:addChild(uBg,3)

    local dBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    dBg:setContentSize(CCSizeMake(G_SW,G_SH))
    dBg:setAnchorPoint(ccp(0.5, 1))
    dBg:setPosition(ccp(self.dialogWidth/2,85))
    dBg:setTouchPriority(-(self.layerNum-1)*20-8)
    dBg:setOpacity(0)
    self.bgLayer:addChild(dBg,3)

    self.curSel = 1
    self:showType()
    -- 确定按钮
    local function confirmFunc()
        if G_checkClickEnable()==false then
		    do
		        return
		    end
	    else
            base.setWaitTime=G_getCurDeviceMillTime()
	    end
    	PlayEffect(audioCfg.mouseClick)

        if self.callFunc then
            self.callFunc(self.curSel)
            self:closeNew()
        end
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 58), getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", confirmFunc, {anchorCcp=ccp(0.5, 0.5),childNum=1,touchNum=9})

end

function showSelRSD:showType()
    if self ~= nil and self.rNode ~= nil then
        self.rNode:removeFromParentAndCleanup(true)
        self.rNode = nil
	end

	self.rNode = CCNode:create()
	self.rNode:setPosition(0,0)
	self.bgLayer:addChild(self.rNode,3)

    local vo = acXpgglVoApi:getAcVo()
    local acCfg = acXpgglVoApi:getCfg()

    self.lNum = 4
    local len=math.ceil(#self.itemList/self.lNum)
    local cellH=145
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv2(self.rNode, ccp(0,100), self.layerNum, CCSizeMake(self.dialogWidth, self.dialogHeight-150), callFun, callFun2, cellH, len, {touchNum = 4})

    G_addScale9Sp(self.rNode,ccp(6,100),"grayAlphaCommonBG.png",CCRect(1,1,1,1),CCSizeMake(self.dialogWidth - 12, self.dialogHeight-150),{anchorCcp=ccp(0,0),childNum=0})

end

function showSelRSD:tvHandler(cell,idx,cellH)
    local vo = acXpgglVoApi:getAcVo()
    local cfg = acXpgglVoApi:getCfg()

    local bgW,bgS = 95,20
    local startPosX = (self.dialogWidth - ((bgW + bgS) * (self.lNum - 1))) / 2

    for i = 1, self.lNum, 1 do
        local rItem = self.itemList[idx * self.lNum + i]
        if rItem then
            G_addItem(cell, self.layerNum, ccp(startPosX,cellH - 5), bgW, rItem, {anchorCcp=ccp(0.5,1), touchNum=5, isShowNum=true})

        local function selType()
            self.curSel = idx * self.lNum + i
            self:showType()
        end
        local spBg = G_addSp(cell, ccp(startPosX,5), "acXpggl_checkUn.png", {callFun = selType,anchorCcp=ccp(0.5,0), childNum=3, layerNum=self.layerNum, touchNum=5})
        if idx * self.lNum + i == self.curSel then
            G_addSp(spBg, getCenterPoint(spBg), "acXpggl_check.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
        end

            startPosX = startPosX + bgW + bgS
        end
    end
    
end

function showSelRSD:tick()

end