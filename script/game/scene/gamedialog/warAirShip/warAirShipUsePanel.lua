warAirShipUsePanel = smallDialog:new()
function warAirShipUsePanel:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 540
    nc.thisH = 440

    G_ap("public/warAirShip/warAirShip_streng", 1, true)
    return nc
end

function warAirShipUsePanel:init(layerNum, item, callBack, drawNum,ptb)
    
    self.layerNum = layerNum
    self.callBack = callBack
    self.drawNum = drawNum
    self.isSel = false
    self.tipStr = ptb and ptb.tipStr or nil
    self.isMark = ptb and ptb.isMark or nil     --勾选后不再弹板
    self.markKey = ptb and ptb.markKey or nil
    self.closeCallBack = ptb and ptb.closeCallBack or nil

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(266, 60, 1, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    -- local titleLb = GetTTFLabel(getlocal("aiTroops_lb41"), 23)
    -- titleLb:setAnchorPoint(ccp(0.5, 0.5))
    -- titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    -- titleLb:setColor(G_mainTitleColor)
    -- self.bgLayer:addChild(titleLb, 2)

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",closeFun,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-G_getW(closeBtnItem)-16,self.thisH-G_getH(closeBtnItem)-8))
    self.bgLayer:addChild(self.closeBtn)
    
    self:initTableView(item, callBack)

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
function warAirShipUsePanel:initTableView(item, callBack)
    local bkgSp=G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-50), "warAirShip_sd_bkg2.png", {anchorCcp=ccp(0.5,1)})
    if item and item.type == "u" and item.key == "gems" then
        G_addSp(bkgSp, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5+25), "resourse_icon_gem.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
    else
        G_addItem(bkgSp, self.layerNum, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5+15), 100, item, {anchorCcp=ccp(0.5,0.5), touchNum=5})
    end
    local nameLb=G_addLb(bkgSp, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5-42), getlocal(item.name), G_getLS(20,16), {anchorCcp=ccp(0.5,1)})

    local tipStr=getlocal("warAirShip_getDialog_cost_tips", {item.num, item.name, self.drawNum})
    if self.tipStr then
        tipStr=self.tipStr
    end
    G_addWrapLb(self.bgLayer, ccp(10, 150), tipStr, G_getLS(20,16), self.thisW-20, {anchorCcp=ccp(0,0.5), lbType="center"})

    if self.isMark then
        local function callFun(p1,p2,idx)
            self.isSel = not self.isSel
            local img = self.isSel and "newUI_check_2.png" or "newUI_check_1.png"
            G_changeSprite(self.sp_sel,img)
        end
        local node = G_addNode(self.bgLayer, ccp(G_SW / 2, 110), {anchorCcp=ccp(0.5,0.5)})
        local sp_sel = G_addSp(node,ccp(0,0),"newUI_check_1.png",{layerNum = self.layerNum,callFun = callFun,anchorCcp = ccp(0,0.5)})
        local lb_sel = G_addLb(node,ccp(G_getPx(sp_sel) + G_getW(sp_sel,true) + 12,0),getlocal("ac_fshh_notice"),G_getLS(18,16),{fColor = ccc3(168,168,168),anchorCcp=ccp(0,0.5)})
        node:setContentSize(CCSizeMake(G_getW(sp_sel) + G_getW(lb_sel),1))
        node:setPositionX(G_getW(bkgSp)*0.5)
        self.sp_sel = sp_sel
    end

    local function hcFun()
        self:close()
        if self.callBack then
            self.callBack()
        end
        if self.isMark then
            if self.isSel then
                G_setCache(self.markKey,"1")
            end
        end
    end
    local confirmBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5 - 50,30), getlocal("confirm"), "newUI_btn1.png", "newUI_btn1.png", hcFun, {touchNum=5, anchorCcp=ccp(1, 0)})

    local function cancelFun()
        if self.closeCallBack then
            self.closeCallBack()
        end
        self:close()
    end
    local cancelBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5 + 50,30), getlocal("cancel"), "newUI_btn2.png", "newUI_btn2.png", cancelFun, {touchNum=5, anchorCcp=ccp(0, 0)})
end

function warAirShipUsePanel:dispose()
    G_rp("public/warAirShip/warAirShip_streng", 1)
    self.thisW = nil
    self.thisH = nil
    
end
