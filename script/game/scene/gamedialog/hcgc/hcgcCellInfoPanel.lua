hcgcCellInfoPanel = smallDialog:new()
function hcgcCellInfoPanel:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 540

    return nc
end


function hcgcCellInfoPanel:dispose()
    self.thisW = nil
    self.thisH = nil
end

function hcgcCellInfoPanel:init(layerNum, pid)

    local cfg=mergeFactoryCfg.mergeProp[pid]
    
    if cfg.productPool then
        self.thisH = 500
    else
        local cellCfgTb=hcgcVoApi:getCellTbByType(cfg.pType)
        local addH=(math.ceil(#cellCfgTb/4)-2)*100
        self.thisH = G_getLS(500, 680)+addH
    end
    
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
    
    local titleLb = GetTTFLabel(getlocal("hcgc_cell_info_title"..cfg.pType), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function closeFun()
        self:close()

        if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr:checkIs72() then
            newGuidMgr:toNextStep()
        end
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

function hcgcCellInfoPanel:initTableView()
    local cfg=mergeFactoryCfg.mergeProp[self.pid]
    
    if cfg.productPool and cfg.upPid==nil then
        self:initBoxUI(cfg)
    else
        self:initDefUI(cfg)
    end
end

function hcgcCellInfoPanel:initDefUI(cfg)
    local cellCfgTb=hcgcVoApi:getCellTbByType(cfg.pType)

    local lockCfg=nil
    local len=math.ceil(#cellCfgTb/4)
    local itemW=80
    for i=1,len do
        for j=1,4 do
            local sx=32+(j-1)*(itemW+50)+itemW*0.5
            local sy=self.thisH-80-itemW*0.5-(itemW+20)*(i-1)

            local idx=(i-1)*4+j
            if cellCfgTb[idx] then
                local iconBkg=G_addSp(self.bgLayer, ccp(sx, sy), "hggc_cellBkg2.png", {anchorCcp=ccp(0.5,0.5)})
                iconBkg:setScale(itemW/G_getW(iconBkg))
                local picStr="hcgc_icon_"..cellCfgTb[idx].id..".png"
                local icon=G_addSp(iconBkg, G_getC(iconBkg), picStr, {anchorCcp=ccp(0.5,0.5)})

                local lv=cellCfgTb[idx].lv
                if lv<=13 then
                    G_addSp(icon, ccp(G_getW(icon)-8, 12), "hcgc_num"..lv..".png", {anchorCcp=ccp(1,0)})
                end

                if cellCfgTb[idx+1] and j<4 then
                    G_addSp(self.bgLayer, ccp(sx+(itemW+50)*0.5, sy), "hcgc_arrow.png", {anchorCcp=ccp(0.5,0.5)})
                end

                if cellCfgTb[idx].unlockFactor and checkPointVoApi:getUnlockChapterNum()<cellCfgTb[idx].unlockFactor  then
                    G_addSp(icon, G_getC(icon), "hcgc_lock.png", {anchorCcp=ccp(0.5,0.5)})
                    if lockCfg==nil then
                        lockCfg=cellCfgTb[idx]
                    end
                end
            end
        end
    end

    if lockCfg==nil then
        do return end
    end

    local function gotoFun()
        self:close()
        G_goToDialog("cn",self.layerNum,true)
    end
    local cBkg=G_addScale9Sp(self.bgLayer, ccp(5,20), "hggc_descBkg.png", CCRect(2, 2, 2, 2), CCSizeMake(self.thisW-10,160), {anchorCcp=ccp(0,0)} )
    local sy=G_getH(cBkg)-35
    G_addWrapLb(cBkg, ccp(5, sy), getlocal("hcgc_task1_unLock_tips", G_getChapterNum(lockCfg.unlockFactor)), 20, G_getW(cBkg)-10-120, {anchorCcp=ccp(0,0.5)})
    G_addBtn(cBkg, self.layerNum, ccp(G_getW(cBkg)-5, sy), getlocal("activity_heartOfIron_goto"), "newUI_btn1.png","newUI_btn1.png", gotoFun, {anchorCcp=ccp(1,0.5), scale=0.8})
    
    sy=sy-20
    G_addSp(cBkg, ccp(G_getW(cBkg)*0.5, 165), "hcgc_line.png", {anchorCcp=ccp(0.5,0.5), scaleX=(G_getW(cBkg)-10)/4})

    local iconBkg=G_addSp(cBkg, ccp(G_getW(cBkg)*0.5, 60), "hggc_cellBkg2.png", {anchorCcp=ccp(0.5,0.5)})
    iconBkg:setScale(itemW/G_getW(iconBkg))
    local picStr="hcgc_icon_"..lockCfg.id..".png"
    local icon=G_addSp(iconBkg, G_getC(iconBkg), picStr, {anchorCcp=ccp(0.5,0.5)})

    G_addSp(icon, ccp(G_getW(icon)-8, 12), "hcgc_num"..lockCfg.lv..".png", {anchorCcp=ccp(1,0)})

    G_addSp(icon, G_getC(icon), "hcgc_lock.png", {anchorCcp=ccp(0.5,0.5)})
end

--宝箱类型的
function hcgcCellInfoPanel:initBoxUI(cfg)
    local iconBkg=G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-55), "hggc_smallBkg.png", {anchorCcp=ccp(0.5,1)})
    G_addSp(iconBkg, ccp(G_getW(iconBkg)*0.5, G_getH(iconBkg)*0.5+20), "hcgc_icon_"..cfg.id..".png", {anchorCcp=ccp(0.5,0.5)})
    G_addWrapLb(iconBkg, ccp(10, G_getH(iconBkg)*0.5-50), getlocal("hcgc_cell_info_desc"), 22, G_getW(iconBkg)-20, {anchorCcp=ccp(0,0.5), lbType="center"})

    local poolTb=hcgcVoApi:getPoolByCfg(cfg)
    local propTb=FormatItem(mergeFactoryCfg[poolTb])

    local len=math.ceil(#propTb/4)
    local itemW=90
    for i=1,len do
        for j=1,4 do
            local sx=32+(j-1)*(itemW+40)+itemW*0.5
            local sy=self.thisH-280-itemW*0.5-(itemW+20)*(i-1)

            local idx=(i-1)*5+j
            local item=propTb[idx]

            if item then
                local iconBkg=G_addSp(self.bgLayer, ccp(sx, sy), "hggc_cellBkg2.png", {anchorCcp=ccp(0.5,0.5)})
                iconBkg:setScale(itemW/G_getW(iconBkg))
                local icon=G_addItem(iconBkg, self.layerNum, G_getC(iconBkg), itemW, item, {anchorCcp=ccp(0.5,0.5), touchNum=2})
                icon:setScale(itemW/G_getW(icon))

                if cfg.productState==2 then
                    G_addSp(iconBkg, G_getC(iconBkg), "hggc_cellMask.png", {anchorCcp=ccp(0.5,0.5)})
                end
            end
        end
    end
end


