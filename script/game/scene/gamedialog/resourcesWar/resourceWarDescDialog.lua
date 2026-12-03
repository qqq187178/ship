resourceWarDescDialog = smallDialog:new()
function resourceWarDescDialog:new(type)

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 528
    nc.thisH = 800
    nc.type=type
    nc.itemH=G_getLS(120, 135)
    return nc
end

function resourceWarDescDialog:init(layerNum, callBack)
    
    self.layerNum = layerNum+10
    self.callBack=callBack

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_SW, G_SH))
    -- touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    local titleLb = GetTTFLabel(getlocal("resourceWar_desc_lb1"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_ColorGreen)
    self.bgLayer:addChild(titleLb, 2)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    local closeBtnItem = GetButtonItem("ac_common_close.png", "ac_common_close_down.png", "ac_common_close_down.png", close)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.thisW - 3, self.thisH+2)


    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- closeBtn:addChild(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn)
    
    self:initTableView()
    
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

--设置对话框里的tableView
function resourceWarDescDialog:initTableView()
    -- local bkg = G_addSp_noPlist(self.bgLayer, "public/resourcesWar/resourceWar_bkg2.jpg", ccp(self.thisW*0.5,self.thisH-50), {anchorCcp=ccp(0.5,1)})

    G_addLabelView(self.bgLayer, self.layerNum, ccp(15,350), CCSizeMake(self.thisW-30,400), getlocal("resourceWar_desc_lb3", {resourceFightCfg.openLv, resourceFightCfg.protectTime/3600, resourceFightCfg.grabRate*100, resourceFightCfg.reductionPeriod[1], resourceFightCfg.reductionPeriod[2]}))

    local infoBkg=G_addScale9Sp(self.bgLayer, ccp(5,80), "ac_common_bkg.png", CCRect(1,1,1,1), CCSizeMake(self.thisW-10,320), {anchorCcp=ccp(0,0)} )
    local infoW=G_getW(infoBkg)
    local infoH=G_getH(infoBkg)
    local titleBkg=G_addSp(infoBkg, ccp(infoW*0.5, infoH-20), "ac_common_rd_title_bkg.png", {anchorCcp=ccp(0.5,0.5)})
    titleBkg:setScaleX(3)
    G_addLb(infoBkg, ccp(infoW*0.5, infoH-20), getlocal("resourceWar_desc_lb2"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    local group=resourcesWarVoApi:getVo().group or 1
    self.rdTb=FormatItem(resourceFightCfg.showRewardList[group].r, true, true)
    self.tvW=infoW
    local len=math.ceil(#self.rdTb/4)
    self.tvH=len*self.itemH+60
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,90), self.layerNum, CCSizeMake(infoW, infoH-60), callFun, callFun2, self.tvH, 1)
    
    local function sureFun()
        self:close()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(infoW*0.5, 10), getlocal("confirm"), "ac_common_btn15.png", "ac_common_btn16.png", sureFun, {anchorCcp=ccp(0.5, 0)})

end

function resourceWarDescDialog:tvHandler(cell,idx,cellH)
    for ii=1,#self.rdTb do
        local posx=20+120*math.floor((ii-1)%4)
        local posy=self.tvH-(self.itemH+15)*math.floor((ii-1)/4)-80
        local rd=self.rdTb[ii]
        local icon=G_addItem(cell, self.layerNum, ccp(posx+20, posy), 80, rd, {anchorCcp=ccp(0,0), touchNum=2, isShowNum=false})
        G_addWrapLb(cell, ccp(posx, posy-2), rd.name, G_getLS(20,16), 116, {anchorCcp=ccp(0,1), lbType="center"})
    end
end


