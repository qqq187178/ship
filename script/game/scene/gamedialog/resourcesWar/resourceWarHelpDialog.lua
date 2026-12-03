resourceWarHelpDialog = smallDialog:new()
function resourceWarHelpDialog:new(type)

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 528
    nc.thisH = 600
    nc.type=type
    
    return nc
end

function resourceWarHelpDialog:init(layerNum, callBack)
    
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
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    touchDialogBg:setContentSize(CCSizeMake(G_SW, G_SH))
    -- touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    local titleLb = GetTTFLabel(getlocal("resourceWar_help_title"), 23)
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
function resourceWarHelpDialog:initTableView()
    local bkg = G_addSp_noPlist(self.bgLayer, "public/resourcesWar/resourceWar_bkg1.jpg", ccp(self.thisW*0.5,self.thisH-50), {anchorCcp=ccp(0.5,1)})
    -- G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-120), "ac_common_close_down.png", {anchorCcp=ccp(0.5,0.5), scale=5})

    local infoBkg=G_addScale9Sp(self.bgLayer, ccp(5,self.thisH-500), "ac_common_bkg.png", CCRect(1,1,1,1), CCSizeMake(self.thisW-10,180), {anchorCcp=ccp(0,0), opacity=255} )
    local infoW=G_getW(infoBkg)
    local infoH=G_getH(infoBkg)
    -- local titleBkg=G_addSp(infoBkg, ccp(infoW*0.5, infoH-20), "ac_common_rd_title_bkg.png", {anchorCcp=ccp(0.5,0.5)})
    -- titleBkg:setScaleX(3)
    G_addLb(bkg, ccp(infoW*0.5, G_getH(bkg)-139), getlocal("resourceWar_help_title2"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    G_addLabelView(infoBkg, self.layerNum, ccp(10,15), CCSizeMake(infoW-20, 260), getlocal("resourceWar_help_desc",{resourceFightCfg.autoTime/3600, resourceFightCfg.serviceGrabRate*100}), {fontsize=20, lbType="left"})
    
    local goldNum=resourceFightCfg.serviceCost
    local function buyFun()
        local function goBuyFun()
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.resourceFight then
                    resourcesWarVoApi:updateData(sData.data.resourceFight)
                    self:close()
                    local vo=resourcesWarVoApi:getVo()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhjj_lb14"),30)
                    playerVoApi:setGems(playerVoApi:getGems()-goldNum)
                end
            end
            socketHelper:resourceWar_vip(realSwitchSubTab)
        end
        local function closeFun()
            self:close()
        end
        if resourcesWarVoApi:canAtt()==true then
            G_checkGem(goldNum,getlocal("resourceWar_lb27",{goldNum}),self.layerNum,goBuyFun,closeFun)
        end
    end

    local lt=resourcesWarVoApi:getLastHelpTime()
    if lt>0 then
        self.timeLb=G_addLb(self.bgLayer, ccp(infoW*0.5, 50), "", G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorRed})
    else
        G_addBtn(self.bgLayer, self.layerNum, ccp(infoW*0.5, 10), getlocal("buy"), "ac_common_btn15.png", "ac_common_btn16.png", buyFun, {touchNum=5, anchorCcp=ccp(0.5, 0)})
        G_addSp(self.bgLayer, ccp(infoW*0.5-10, 80), "IconGold.png", {anchorCcp=ccp(1,0.5)})
        G_addLb(self.bgLayer, ccp(infoW*0.5-10, 80), goldNum, 22, {anchorCcp=ccp(0,0.5)})
    end

    base:addNeedRefresh(self)
end

function resourceWarHelpDialog:tick()
    if self.timeLb then
        local lt=resourcesWarVoApi:getLastHelpTime()
        if lt>0 then
            self.timeLb:setString(getlocal("resourceWar_help_lb", {G_getTimeStr(lt)}))
        end
    end
end

function resourceWarHelpDialog:dispose()
    base:removeFromNeedRefresh(self)
end
