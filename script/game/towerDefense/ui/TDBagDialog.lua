TDBagDialog = smallDialog:new()

function TDBagDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function TDBagDialog:init(layerNum, lockRedTb, refreshFun)
    G_ap("public/towerDefence/tdBag", 1, true)
    G_ap("public/towerDefence/tdMapCell")
    for i=1,16 do
        G_ap("public/towerDefence/tower/tower_t"..i)
    end
    
    self.layerNum = layerNum
    self.lockRedTb=lockRedTb
    self.isTouch = false
    self.isUseAmi = true
    self.thisW=580
    self.thisH=880

    local titleStr=getlocal("td_lb12")

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("td_bag_bkg.png", CCRect(266, 60, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(self.thisW, self.thisH)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    local function nilFunc()
        self:close()
    end

    local closeBtnItem = GetButtonItem("td_bag_btn_close.png","td_bag_btn_close.png","td_bag_btn_close.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    
    --------------------------------------------------
    local titleLb = GetTTFLabel(titleStr, G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    
    local bkg=G_addScale9Sp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-50), "td_bag_bkg3.png", CCRect(25,25,1,1), CCSizeMake(self.thisW-10, 200), {anchorCcp=ccp(0.5,1), layerNum=self.layerNum, callFun=function()end, touchNum=5} )
    G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-50), "td_bag_bkg4.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(self.bgLayer, ccp(self.thisW*0.5, self.thisH-65), getlocal("td_lb5"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    -- top
    self.tvH=self.thisH-80
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.thisW, self.tvH), callFun, callFun2, self.tvH, 1)

    local function updateFun()
        if self.tv then
            self.tv:reloadData()
        end
        if refreshFun then
            refreshFun()
        end
    end
    self.updateFun=updateFun
    eventDispatcher:addEventListener("Event_refresh_bag_tower",self.updateFun)
end

function TDBagDialog:updateUI()
    if self.tv then
        self.tv:reloadData()
    end
end

function TDBagDialog:tvHandler(cell,idx,cellH)
    local towerTb=TDSelectChapterVoApi:getUseTowerb()
    local function setHandler(a,b,six)
        chapterTaskVoApi:stopCurStep()
        local six1=math.floor(six/10000)
        local towerId=six%10000

        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.towerDefence then
                TDSelectChapterVoApi:update(sData.data.towerDefence)
                
                self:updateUI()
            end
        end
        socketHelper:towerDefence_set(towerId, six1, realSwitchSubTab)
    end

    local cardW=135
    local lx=G_getCenterSx(self.thisW,cardW,4,0)
    for i=1,4 do
        local sx=lx+(i-1)*cardW
        local sy=self.tvH-160
        local bkgSp=G_addSp(cell, ccp(sx, sy), "td_bag_bkg2.png", {anchorCcp=ccp(0.5,0), scale=1.4})
        
        local towerId=towerTb[i]
        if towerId and towerId>0 then
            local towerVo=TDTowerSpVo:new(towerId)
            TDTowerSp:new(towerVo, bkgSp, self.layerNum, true, 0.4)
        end

        sy=sy-30
        G_addSp(cell, ccp(sx, sy), "td_bag_arrow.png", {anchorCcp=ccp(0.5,1)})
        G_addSp(cell, ccp(sx, sy), "td_bag_line.png", {anchorCcp=ccp(0.5,1)})

        sy=sy-65
        for j=1,4 do
            sy=sy-120
            local startIdx=(i-1)*4+j
            local towerId2=towerDefenceCfg.casemateList[startIdx].cid
            local opacity=(towerId and towerId==towerId2) and 255 or 0
            local bkgSp2=G_addScale9Sp(cell, ccp(sx, sy), "td_sel_kuang.png", CCRect(66,66,1,1), CCSizeMake(105, 105), {anchorCcp=ccp(0.5,0), opacity=opacity, layerNum=self.layerNum, touchNum=2, tag=10000*i+towerId2, callFun=setHandler})
            local towerVo=TDTowerSpVo:new(towerId2, true)
            local tower=TDTowerSp:new(towerVo, bkgSp2, self.layerNum)

            local function showShipInfo()
                TDTowerTip:showDialog(self.layerNum+1, towerVo)
            end
            G_addBtn(tower.bkgSp, self.layerNum, ccp(G_getW(tower.bkgSp)-25,G_getH(tower.bkgSp)-5), "", "td_btn_info.png", "td_btn_info.png", showShipInfo, {anchorCcp=ccp(1,1), childNum=2})

            if towerVo.isLock==true then
                local function callFun()
                    TDTowerTip:showDialog(self.layerNum+1, towerVo)
                end
                G_addSp(bkgSp2, ccp(100,10), "td_sel_lock.png", {anchorCcp=ccp(1,0), scale=0.5})
                G_addScale9Sp(bkgSp2, ccp(0,0), "BlackBg.png", CCRect(2,2,2,2), CCSizeMake(G_getW(tower.bkgSp), G_getH(tower.bkgSp)+20), {anchorCcp=ccp(0,0), childNum=3, opacity=0, layerNum=self.layerNum, callFun=callFun})
            end

            local needShip=towerVo.cfg.needShip
            if needShip then
                local shipId=tonumber(RemoveFirstChar(needShip[1]))
                local hasNum=tankVoApi:getTankCountByItemId(shipId)
                local lockTb=TDSelectChapterVoApi:getTowerLockTb()
                local isOpen=lockTb and lockTb[towerVo.cid]==1

                if hasNum>=needShip[2] and isOpen==false then
                    G_addSp(bkgSp2, ccp(20, 80), "IconTip.png" , {anchorCcp=ccp(0.5,0.5), scale=0.8})
                end
            end
        end
        
    end
end

function TDBagDialog:dispose()
    G_rp("public/towerDefence/tdBag", 1)
    G_rp("public/towerDefence/tdMapCell")
    for i=1,16 do
        G_rp("public/towerDefence/tower/tower_t"..i)
    end
    eventDispatcher:removeEventListener("Event_refresh_bag_tower",self.updateFun)
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end
