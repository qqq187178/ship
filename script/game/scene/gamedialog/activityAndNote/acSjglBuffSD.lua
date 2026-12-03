acSjglBuffSD=newSmallDialog:new()

function acSjglBuffSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acSjglBuffSD:disposeOther()

end

function acSjglBuffSD:initContent()

    G_addScale9Sp(self.bgLayer,ccp(6,150),"grayAlphaCommonBG.png",CCRect(1,1,1,1),CCSizeMake(self.dialogWidth-12,200),{anchorCcp=ccp(0,0),childNum=0})

    local vo = acSjglVoApi:getAcVo()
    local acCfg = acSjglVoApi:getCfg()

    local temp = {}
    for k, v in pairs(acCfg.speedType) do
        temp[v] = k
    end
    self.curSel = vo.speedType and temp[vo.speedType] or 1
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

        local function closefunc()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhjj_lb4"),30)
            self:closeNew()
        end
        local vo = acSjglVoApi:getAcVo()
        local acCfg = acSjglVoApi:getCfg()

        acSjglVoApi:selType(acCfg.speedType[self.curSel],closefunc)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 50), getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", confirmFunc, {anchorCcp=ccp(0.5, 0.5),childNum=1})

    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, 110), getlocal("ac_sjgl_lb4",{}), G_getLS(20,18), self.dialogWidth-40, {anchorCcp = ccp(0.5,0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter, fColor = ccc3(227,130,109)})
end

function acSjglBuffSD:showType()
    if self ~= nil and self.rNode ~= nil then
		self.rNode:removeFromParentAndCleanup(true)
		self.rNode = nil
	end

	self.rNode = CCNode:create()
	self.rNode:setPosition(0,0)
	self.bgLayer:addChild(self.rNode,3)

    local vo = acSjglVoApi:getAcVo()
    local acCfg = acSjglVoApi:getCfg()

    local space = 100
    local startX,posY = 25,270
    for k, v in pairs(acCfg.speedType) do
        local picName = "acSjgl_iconBg.png"
        if k == self.curSel then
            picName = "acSjgl_iconBgDown.png"
        end

        local function selType()
            self.curSel = k
            self:showType()
        end
        local spBg = G_addSp(self.rNode, ccp(startX,posY), picName, {callFun = selType,anchorCcp=ccp(0,0.5), childNum=3, layerNum=self.layerNum, touchNum=5})
        G_addSp(spBg, getCenterPoint(spBg), "acSjgl_"..v..".png", {anchorCcp=ccp(0.5,0.5), childNum=3})
        G_addWrapLb(spBg, ccp(G_getW(spBg)/2, -8), getlocal("ac_sjgl_typeName_"..v,{}), G_getLS(18,16), G_getW(spBg), {anchorCcp = ccp(0.5,1), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentTop})

        startX = startX + space
    end
    
end

function acSjglBuffSD:tick()

end