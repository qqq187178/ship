warAirShipHCPanel = smallDialog:new()
function warAirShipHCPanel:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 540
    nc.thisH = 440

    G_ap("public/warAirShip/warAirShip_streng", 1, true)
    return nc
end

function warAirShipHCPanel:init(layerNum, item, cfg, callBack)
    
    self.layerNum = layerNum
    self.callBack=callBack

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(266, 60, 1, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("heroMiniSter_lb38"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",closeFun,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    closeBtnItem:setScale(1.1)
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-G_getW(closeBtnItem)-22,self.thisH-G_getH(closeBtnItem)-8))
    self.bgLayer:addChild(self.closeBtn)
    
    self:initTableView(item, cfg, callBack)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

--设置对话框里的tableView
function warAirShipHCPanel:initTableView(item, cfg, callBack)
    local hcId=cfg.composeSid or cfg.composeAid
    local spId=cfg.sfid or cfg.fid
    local hcItem=warAirShipStrengApi:getItemByPid(hcId)
    local spNameStr=getlocal("warAirShip_sp_name_sp", {hcItem.name})

    local bkgSp=G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-50), "warAirShip_sd_bkg2.png", {anchorCcp=ccp(0.5,1)})

    -- 图标
    if cfg.composeAid then -- 飞艇图标
        local icon = G_addItem(bkgSp, self.layerNum, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5+15), 100, hcItem, {anchorCcp=ccp(0.5,0.5), touchNum=5, isNoBg=true})
        icon:setScale(2.0)
    else
        G_addItem(bkgSp, self.layerNum, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5+15), 100, hcItem, {anchorCcp=ccp(0.5,0.5), touchNum=5})
    end
    
    local nameLb=G_addLb(bkgSp, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5-50), getlocal(hcItem.name), G_getLS(20,16), {anchorCcp=ccp(0.5,1)})

    local tipStr=getlocal("warAirShip_store_hc",{cfg.needNums, spNameStr, hcItem.name})
    G_addWrapLb(self.bgLayer, ccp(10, 136), tipStr, G_getLS(20,16), self.thisW-20, {anchorCcp=ccp(0,0.5), lbType="center"})

    local function hcFun()
        local function initDataFun(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true and G_checkCanRrefreshAfterRequest(self) == true then
                warAirShipVoApi:initData(sData.data.userairship)
                if self.callBack then
                    self.callBack()
                end
                self:close()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warAirShip_store_hc_success"),30)
            end
        end
        local hasNum=warAirShipVoApi:getNumByPid(spId)
        if hasNum<cfg.needNums then
            local needStr=getlocal("warAirShip_store_hc_need", {cfg.needNums})
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),needStr,30)
        else
            socketHelper:airship_coms(hcId, initDataFun)
        end
    end
    if hcItem.eType=="a" then
        local function gotoFun()
            if self.callBack then
                self.callBack()
            end
            self:close()
        end
        G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5,25), getlocal("resourceWar_lb13"), "newUI_btn1.png", "newUI_btn1.png", gotoFun, {touchNum=5, anchorCcp=ccp(0.5,0)})
    else
        G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5,25), getlocal("heroMiniSter_lb38"), "newUI_btn1.png", "newUI_btn1.png", hcFun, {touchNum=5, anchorCcp=ccp(0.5,0)})
    end

end

function warAirShipHCPanel:dispose()
    G_rp("public/warAirShip/warAirShip_streng", 1)
    self.thisW = nil
    self.thisH = nil
    
end
