tankAdventureZLSD=newSmallDialog:new()

function tankAdventureZLSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH

    G_ap("public/acLhlj/acLhlj_ac_gift")
    G_ap("public/acLhlj/acLhljImage1")
    G_ap("boatImage/newUI2/newUI_iconFlicker")

    return nc
end

function tankAdventureZLSD:initOtherParams(params)

end

function tankAdventureZLSD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    if self.titleLb then
        self.titleLb:setVisible(false)
    end

    local closeFunc = function()
        self.needRefresh = nil
        self:close()
    end
    local mask = G_addScale9Sp(self.bgLayer, ccp(0,0), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(G_SW,G_SH), {touchNum = 1,callFun = closeFunc,opacity = 0,layerNum = self.layerNum, anchorCcp = ccp(0,0)})

    local mw,mh = 553,856
    self.cfg = tankAdventureVoApi:getCfg()

    local bg = G_addSp_noPlist(self.bgLayer, "public/acLhlj/ac_lhlj_czlb_bkg.png", ccp(G_SW /2,G_SH/2), {anchorCcp=ccp(0.5,0.5)})
    G_addSp_noPlist(bg, "public/tankAdventure/tankAdventure_zlBanner.png", ccp(G_getW(bg)/2,G_getH(bg)), {anchorCcp=ccp(0.5,1), childNum=0})
    local titleBg = G_addSp(bg,ccp(mw / 2,G_getH(bg) + 4),"ac_lhlj_detail_tbg.png",{anchorCcp = ccp(0.5,1), childNum=1})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("crazytank_giftlist_cz"),G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.bg = bg

    G_addSp(titleBg,ccp(mw - 25,G_getH(titleBg) - 4),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1), touchNum=6, childNum=1})

    -- 领奖按钮
    local function getReward()
        if tankAdventureVoApi:checkHasZlReward() == false then
            G_showTipsDialog(getlocal("no_award_can_draw"))
            do return end
        end
        self:getPassReward()
    end
    local btnReward, btnMenu, btnLb = G_addBtn(bg,self.layerNum,ccp(G_getW(bg)*0.5, 50),getlocal("activity_fqdzz_one_key_reward"),"ac_lhlj_btn_green.png","ac_lhlj_btn_green.png",getReward,{anchorCcp=ccp(0.5,0.5), touchNum=6})
    self.btnReward = btnReward
    btnLb:setColor(ccc3(52,39,24))
    local tvY = 100
    local tvH = mh-280-tvY
    G_addScale9Sp(bg, ccp(0,tvH+tvY), "ac_lhlj_detail_tbg.png", CCRect(5,5, 1, 1), CCSizeMake(G_getW(bg),G_SH), {touchNum = 5,callFun = function()end,opacity = 0,layerNum = self.layerNum, anchorCcp = ccp(0,0)})
    G_addScale9Sp(bg, ccp(0,tvY), "ac_lhlj_detail_tbg.png", CCRect(5,5, 1, 1), CCSizeMake(G_getW(bg),G_SH), {touchNum = 5,callFun = function()end,opacity = 0,layerNum = self.layerNum, anchorCcp = ccp(0,1)})


    -- TableView
    self.tvDataTb = self.cfg.battlePass
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(540, tvH),nil)
    self.tv:setPosition(15, tvY)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.bg:addChild(self.tv)

    -- 充值按钮
    local zgFlag = tankAdventureVoApi:getZgFlag() -- 直购状态

    local payIdx = G_isGermony() and self.cfg.battlePassPay.GEM[1] or self.cfg.battlePassPay.CN[1]
    local function buyFun()
        local parStr=(zgmatchCfg.gjwf+payIdx-1)
        G_gotoPay(payIdx,parStr,self.layerNum)
        self:close()
        G_closeAllCommonDialog()
    end
    if zgFlag == false then
        local leftBuyStr=G_getMoneyName2(payIdx)
        local btn,xx,lb = G_addBtn(bg,self.layerNum,ccp(G_getW(bg)*0.5, G_getH(bg)-220),leftBuyStr,"ac_lhlj_gift_btn.png","ac_lhlj_gift_btn.png",buyFun,{anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=1})
        lb:setColor(ccc3(0,0,0))
    end

    self:refreshView()
end

function tankAdventureZLSD:getPassReward()
    local function callback()
        self:refreshView()
        -- -- 刷新领奖按钮状态
        -- if self.btnReward then

        -- end
    end

    tankAdventureVoApi:getZLReward(callback)
end

function tankAdventureZLSD:eventHandler(handler,fn,idx,cel)
    local cellW = 523
    local cellH = 120
    if fn=="numberOfCellsInTableView" then
        return #self.tvDataTb
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(cellW,cellH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local maxLevel = tankAdventureVoApi:getMaxLevel()
        local zgFlag = tankAdventureVoApi:getZgFlag() -- 直购状态
        local rIdx = idx+1
        local rState = tankAdventureVoApi:getZlRData(rIdx) or {} -- 奖励领取状态
        local finishFlag = tankAdventureVoApi:checkHasZlRewardByIdx(rIdx)
        local iconW = 80

        local bg = G_addScale9Sp(cell, ccp(0,cellH-3), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(522,cellH-6), {anchorCcp = ccp(0,1)})
        
        local function addIconTips(parent, pos, rFlag)
            if finishFlag == 0 then

            else
                if rFlag and rFlag == 1 then -- 领完了
                    local maskSp = G_addScale9Sp(parent, pos, "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=180, childNum=3})
                    G_addLb(maskSp, ccp(G_getW(maskSp)/2, G_getH(maskSp)/2), getlocal("activity_hadReward"), G_getLS(18,14), {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorGreenNew})
                else -- 没领过
                    G_addRectFlicker3(parent,5,iconW,iconW,pos,4)
                end
            end
        end

        local cfg = self.tvDataTb[rIdx]
        local itemIcon = G_addItem(bg,self.layerNum,ccp(66,cellH*0.5),iconW, FormatItem(cfg.freeReward)[1] ,{anchorCcp = ccp(0.5,0.5), touchNum=3,isShowNum=true})
        addIconTips(bg, ccp(G_getPx(itemIcon), G_getPy(itemIcon)), rState[1])
        local sx = 173
        if idx>0 then
            G_addSp(bg,ccp(sx, cellH-46),"ac_lhlj_gift_proBkg.png",{anchorCcp = ccp(0.5,0)})
            if maxLevel and maxLevel>=cfg.index then
                G_addSp(bg,ccp(sx, cellH-46),"ac_lhlj_gift_pro.png",{anchorCcp = ccp(0.5,0)})
            end
        end
        local lvBkg = G_addSp(bg,ccp(sx, cellH-22),"ac_lhlj_gift_cell_lb_bkg.png",{anchorCcp = ccp(0.5,1)})
        local levelNeed = Split(cfg.level, ",")
        G_addLb(lvBkg, ccp(G_getW(lvBkg)*0.5, G_getH(lvBkg)*0.5+3), levelNeed[2].."-"..levelNeed[3], 20, {anchorCcp = ccp(0.5,0.5)})

        local lbBkg = G_addScale9Sp(bg, ccp(sx, G_getPy(lvBkg)-G_getH(lvBkg)+10), "ac_lhlj_gift_cell_lv_bkg.png", CCRect(23,5, 1, 1), CCSizeMake(100,25), {anchorCcp = ccp(0.5,1),opacity=200})
        G_addLb(lbBkg, ccp(G_getW(lbBkg)*0.5, G_getH(lbBkg)*0.5+2), getlocal("tankAdventure_levelLb"..levelNeed[1]), 16, {anchorCcp = ccp(0.5,0.5),fColor=ccc3(0,0,0)})
        
        local payR = FormatItem(cfg.payReward, nil, true)
        for k, v in pairs(payR) do
            local rdIcon = G_addItem(bg,self.layerNum,ccp(280+(k-1)*(iconW+5),cellH*0.5),iconW, v ,{anchorCcp = ccp(0.5,0.5), touchNum=3,isShowNum=true})
            if zgFlag==false then
                local ix = G_getPx(rdIcon)
                local iy = G_getPy(rdIcon)
                G_addScale9Sp(bg, ccp(ix, iy), "BlackAlphaBg.png", CCRect(3,3,1,1), CCSizeMake(iconW, iconW),{anchorCcp=ccp(0.5, 0.5)} ) 
                G_addSp(bg, ccp(ix, iy), "ac_lhlj_gift_lock.png", {anchorCcp = ccp(0.5,0.5)})
            else
                -- 直购奖励领取状态
                addIconTips(bg, ccp(G_getPx(rdIcon), G_getPy(rdIcon)), rState[2])
            end
        end

        local bx = 435
        local by = cellH*0.5-5
        if state == 0 then -- 没达到条件
            G_addLb(bg, ccp(bx, by), getlocal("local_war_incomplete"),G_getLS(22,20), { anchorCcp = ccp(0.5, 0.5),fColor=ccc3(0,0,0)})
        elseif state == 2 then -- 领完了
            G_addLb(bg, ccp(bx, by), getlocal("activity_hadReward"),G_getLS(22,20), { anchorCcp = ccp(0.5, 0.5),fColor=ccc3(0,0,0)})
        elseif state == 1 then -- 领奖

        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function tankAdventureZLSD:refreshView()
    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function tankAdventureZLSD:dispose()
    G_rp("public/acLhlj/acLhlj_ac_gift")
    G_rp("public/acLhlj/acLhljImage1")  
    G_rp("boatImage/newUI2/newUI_iconFlicker")

    G_rj("public/acLhlj/ac_lhlj_czlb_bkg.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end