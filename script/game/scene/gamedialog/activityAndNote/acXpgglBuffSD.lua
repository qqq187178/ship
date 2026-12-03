acXpgglBuffSD=newSmallDialog:new()

function acXpgglBuffSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acXpgglBuffSD:disposeOther()

end

function acXpgglBuffSD:initContent()
    self.closeBtn:setPosition(9999,9999)
    G_addScale9Sp(self.bgLayer,ccp(6,105),"grayAlphaCommonBG.png",CCRect(1,1,1,1),CCSizeMake(self.dialogWidth-12,185),{anchorCcp=ccp(0,0),childNum=0})

    local vo = acXpgglVoApi:getAcVo()
    local acCfg = acXpgglVoApi:getCfg()

    self.curSel = (vo.core ~= 0) and vo.core or 1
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
        local vo = acXpgglVoApi:getAcVo()
        local acCfg = acXpgglVoApi:getCfg()

        acXpgglVoApi:selCore(self.curSel,closefunc)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 58), getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", confirmFunc, {anchorCcp=ccp(0.5, 0.5),childNum=1})

end

function acXpgglBuffSD:showType()
    if self ~= nil and self.rNode ~= nil then
		self.rNode:removeFromParentAndCleanup(true)
		self.rNode = nil
	end

	self.rNode = CCNode:create()
	self.rNode:setPosition(0,0)
	self.bgLayer:addChild(self.rNode,3)

    local vo = acXpgglVoApi:getAcVo()
    local acCfg = acXpgglVoApi:getCfg()

    local space = 110
    local startX,posY = 22,200
    for k, v in pairs(mechaVoApi:getCfg("coreList")) do
        local function selType()
            self.curSel = k
            self:showType()
        end
        local spBg = G_addSp(self.rNode, ccp(startX,posY), "mecha_cpuIconBg.png", {callFun = selType,anchorCcp=ccp(0,0.5), childNum=3, layerNum=self.layerNum, touchNum=5})
        G_addSp(spBg, getCenterPoint(spBg), "mecha_cpuIcon"..(v.core)..".png", {anchorCcp=ccp(0.5,0.5), childNum=3, scale=0.4})
        local gouBg = G_addSp(spBg, ccp(G_getW(spBg)-40,0), "acXpggl_gouBg.png", {anchorCcp=ccp(0,0), childNum=3})
        if k == self.curSel then
            G_addSp(gouBg, getCenterPoint(gouBg), "acXpggl_gou.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
        end

        startX = startX + space
    end
    
end

function acXpgglBuffSD:tick()

end