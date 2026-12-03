hcgcCellLockPanel = smallDialog:new()
function hcgcCellLockPanel:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 540
    nc.thisH = 460

    return nc
end


function hcgcCellLockPanel:dispose()
    self.thisW = nil
    self.thisH = nil
end

function hcgcCellLockPanel:init(layerNum, pid)
    
    self.layerNum = layerNum
    self.pid=pid

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(266, 60, 1, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("hcgc_cell_lock"), 23)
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
    
    self:initTableView()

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

function hcgcCellLockPanel:initTableView()
    local iconBkg=G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-55), "hggc_smallBkg.png", {anchorCcp=ccp(0.5,1)})
    G_addSp(iconBkg, ccp(G_getW(iconBkg)*0.5, G_getH(iconBkg)*0.5+20), "hcgc_icon_"..self.pid..".png", {anchorCcp=ccp(0.5,0.5)})

    local needChapterNum=mergeFactoryCfg.mergeProp[self.pid].unlockFactor
    G_addWrapLb(iconBkg, ccp(10, -30), getlocal("hcgc_task1_unLock_tips", G_getChapterNum(needChapterNum)), 22, G_getW(iconBkg)-20, {anchorCcp=ccp(0,0.5), lbType="center"})

    local function gotoFun()
        if G_getCache("hcgc_task_guid1")~="true" then
            G_setCache("hcgc_task_guid1", "true")
            hcgcGuide:toNextStep(1, nil, "hcgc_task_guid1")
        end
        self:close()
        G_goToDialog("cn",self.layerNum,true)
    end

    local btnX=self.thisW*0.5
    G_addBtn(self.bgLayer, self.layerNum, ccp(btnX, 20), getlocal("activity_heartOfIron_goto"), "newUI_btn3.png","newUI_btn3.png", gotoFun, {anchorCcp=ccp(0.5,0)})

    if G_getCache("hcgc_task_guid1")~="true" then
        hcgcGuide:toNextStep(1, 1, "hcgc_task_guid1")
    end
end


