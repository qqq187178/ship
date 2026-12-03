acQdzlSelRTypeSD=newSmallDialog:new()

function acQdzlSelRTypeSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acQdzlSelRTypeSD:dispose()
    if self.operateCallBack then
        self.operateCallBack()
    end
end

function acQdzlSelRTypeSD:initOtherParams(params)
    if params.operateCallBack then
        self.operateCallBack = params.operateCallBack
    end
end

function acQdzlSelRTypeSD:initContent()
    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    backSprite:setContentSize(CCSizeMake(self.dialogWidth-10,170))
    backSprite:setAnchorPoint(ccp(0.5, 0))
    backSprite:setPosition(ccp(self.dialogWidth / 2,95))
    backSprite:setOpacity(150)
    self.bgLayer:addChild(backSprite,1)

    G_addLb(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-70), getlocal("acQdzl_lb5",{}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=2, fColor=ccc3(227,191,108)})

    self.curChoose = 1
    self:refresh()

    local vo = acQdzlVoApi:getAcVo()
    local cfg = acQdzlVoApi:getCfg()

    local function showRdFunc()
        local function callBack()
            
        end
        acQdzlVoApi:showRwdSD(self.layerNum+1,self,callBack)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2 - 125,50), getlocal("ac_ryml_tab1"), "newUI_btn2.png", "newUI_btn2.png", showRdFunc, {anchorCcp=ccp(0.5,0.5), touchNum=4})

    local function sureFunc()
        local function callBack()
            self:closeNew()
            self.parent:refresh()
            -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_siren_shoRd_lb12"),28)
        end
        acQdzlVoApi:choose(self.curChoose,callBack)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2 + 125,50), getlocal("confirm"), "newUI_btn1.png", "newUI_btn1.png", sureFunc, {anchorCcp=ccp(0.5,0.5), touchNum=4})
end

function acQdzlSelRTypeSD:refresh()
    if self ~= nil and self.rNode ~= nil then
		self.rNode:removeFromParentAndCleanup(true)
		self.rNode = nil
	end

	self.rNode = CCNode:create()
	self.rNode:setPosition(0,0)
	self.bgLayer:addChild(self.rNode,7)

    local vo = acQdzlVoApi:getAcVo()
    local cfg = acQdzlVoApi:getCfg()

    local itemW = 150 -- self.dialogWidth, self.dialogHeight
    local totalW = 130 * #cfg.rChoose - 10
    local tabNum = #cfg.rChoose
    local posXTb = G_getIconSequencePosx(2, self.dialogWidth/tabNum, self.dialogWidth/2, tabNum)
    for k, v in pairs(cfg.rChoose) do
        local bgPic = (self.curChoose == v) and "acQdzl_rBg1.png" or "acQdzl_rBg0.png"
        local function changeIdx()
            self.curChoose = v
            self:refresh()
        end
        local bg = G_addSp(self.rNode, ccp(posXTb[k],195), bgPic, {touchNum=4,callFun=changeIdx,layerNum=self.layerNum,anchorCcp=ccp(0.5,0.5),childNum=2})
        if self.curChoose == v then
            G_addSp(self.rNode, ccp(posXTb[k],195), "acQdzl_rBg2.png", {anchorCcp=ccp(0.5,0.5),childNum=2})
        end
        local str = "acQdzl_rIconT"..v..".png"
        G_addSp(self.rNode, ccp(posXTb[k],195), str, {anchorCcp=ccp(0.5,0.5),childNum=3})
        
        G_addLb(bg, ccp(G_getW(bg)/2,-15), getlocal("acQdzl_rType"..v), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=3})
    end
end