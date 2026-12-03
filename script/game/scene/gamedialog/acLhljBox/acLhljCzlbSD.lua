acLhljCzlbSD=newSmallDialog:new()

function acLhljCzlbSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH

    G_ap("public/acLhlj/acLhlj_ac_gift")
    return nc
end

function acLhljCzlbSD:initOtherParams(params)

end

function acLhljCzlbSD:initContent()
    local vo = acLhljBoxVoApi:getVo()
    self.curIdx = 1
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    local closeFunc = function()
        self.needRefresh = nil
        self:close()
    end
    local mask = G_addScale9Sp(self.bgLayer, ccp(0,0), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(G_SW,G_SH), {touchNum = 1,callFun = closeFunc,opacity = 0,layerNum = self.layerNum, anchorCcp = ccp(0,0)})

    local mw,mh = 553,856
    self.cfg = acLhljBoxVoApi:getCfg()

    local bg = G_addSp_noPlist(self.bgLayer, "public/acLhlj/ac_lhlj_czlb_bkg.png", ccp(G_SW /2,G_SH - 160), {anchorCcp=ccp(0.5,1)})
    local titleBg = G_addSp(bg,ccp(mw / 2,G_getH(bg) + 4),"ac_lhlj_detail_tbg.png",{anchorCcp = ccp(0.5,1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("crazytank_giftlist_cz"),G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.bg = bg

    G_addSp(titleBg,ccp(mw - 25,G_getH(titleBg) - 4),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1), touchNum=5})


    local tvH = mh-280
    local tvY = 15
    G_addScale9Sp(bg, ccp(0,tvH), "ac_lhlj_detail_tbg.png", CCRect(5,5, 1, 1), CCSizeMake(G_SW,G_SH), {touchNum = 4,callFun = function()end,opacity = 0,layerNum = self.layerNum, anchorCcp = ccp(0,0)})
    G_addScale9Sp(bg, ccp(0,tvY), "ac_lhlj_detail_tbg.png", CCRect(5,5, 1, 1), CCSizeMake(G_SW,G_SH), {touchNum = 4,callFun = function()end,opacity = 0,layerNum = self.layerNum, anchorCcp = ccp(0,1)})

    self.tvDataTb = acLhljBoxVoApi:getCfg().rolefdlist
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(540, tvH),nil)
    self.tv:setPosition(15, tvY)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.bg:addChild(self.tv)

    local payIdx = G_isGermony() and self.cfg.rolefd.GEM[1] or self.cfg.rolefd.CN[1]
    local function buyFun()
        local parStr=(zgmatchCfg.lhljBox+payIdx-1)
        local layerNum = self.layerNum
        self:closeNew()
        G_gotoPay(payIdx,parStr,layerNum)
        G_closeAllCommonDialog()
    end
    if vo.active.giftCharge==nil or vo.active.giftCharge[2]==nil or vo.active.giftCharge[2]<1 then
        local leftBuyStr=G_getMoneyName2(payIdx)
        local btn,xx,lb = G_addBtn(bg,self.layerNum,ccp(G_getW(bg)*0.5, G_getH(bg)-220),leftBuyStr,"ac_lhlj_gift_btn.png","ac_lhlj_gift_btn.png",buyFun,{anchorCcp=ccp(0.5,0.5), touchNum=5})
            lb:setColor(ccc3(0,0,0))
    end

    self:refreshView()
end

function acLhljCzlbSD:eventHandler(handler,fn,idx,cel)
    local cellW = 523
    local cellH = 120
    if fn=="numberOfCellsInTableView" then
        return #self.tvDataTb
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(cellW,cellH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bg = G_addScale9Sp(cell, ccp(0,cellH-3), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(522,cellH-6), {anchorCcp = ccp(0,1)})
        
        local vo = acLhljBoxVoApi:getVo()        
        local cfg = self.tvDataTb[idx+1]
        local iconW = 80
        local roleData = acLhljBoxVoApi:getRoleGrowUpData()
        local info = roleData.rolefdlist[idx+1]
        G_addItem(bg,self.layerNum,ccp(66,cellH*0.5),iconW, FormatItem(cfg.free)[1] ,{anchorCcp = ccp(0.5,0.5), islhlj=true, touchNum=3})

        -- local icon = G_getItemIcon2(FormatItem(cfg.free)[1], iconW, true, self.layerNum, nil, {anchorCcp = ccp(0.5,0.5), zorder = 1, priority = -(self.layerNum - 1) * 20 - 3, nox=true})
        -- icon:setAnchorPoint(ccp(0.5, 0.5))
        -- icon:setPosition(ccp(66,cellH*0.5))
        -- bg:addChild(icon)

        local sx = 173
        if idx>0 then
            G_addSp(bg,ccp(sx, cellH-46),"ac_lhlj_gift_proBkg.png",{anchorCcp = ccp(0.5,0)})
            if vo.level>=cfg.num then
                G_addSp(bg,ccp(sx, cellH-46),"ac_lhlj_gift_pro.png",{anchorCcp = ccp(0.5,0)})
            end
        end
        local lvBkg = G_addSp(bg,ccp(sx, cellH-22),"ac_lhlj_gift_cell_lb_bkg.png",{anchorCcp = ccp(0.5,1)})
        G_addLb(lvBkg, ccp(G_getW(lvBkg)*0.5, G_getH(lvBkg)*0.5+3), cfg.num, 25, {anchorCcp = ccp(0.5,0.5)})

        local lbBkg = G_addScale9Sp(bg, ccp(sx, G_getPy(lvBkg)-G_getH(lvBkg)+10), "ac_lhlj_gift_cell_lv_bkg.png", CCRect(23,5, 1, 1), CCSizeMake(100,25), {anchorCcp = ccp(0.5,1),opacity=200})
        G_addLb(lbBkg, ccp(G_getW(lbBkg)*0.5, G_getH(lbBkg)*0.5+2), getlocal("crazytank_giftlist_cz_r"), 16, {anchorCcp = ccp(0.5,0.5),fColor=ccc3(0,0,0)})

        local rdIcon = G_addItem(bg,self.layerNum,ccp(280,cellH*0.5),iconW, FormatItem(cfg.r)[1] ,{anchorCcp = ccp(0.5,0.5), islhlj=true, touchNum=3})

        -- local rdIcon = G_getItemIcon2(FormatItem(cfg.free)[1], iconW, true, self.layerNum, nil, {anchorCcp = ccp(0.5,0.5), zorder = 1, priority = -(self.layerNum - 1) * 20 - 3, nox=true})
        -- rdIcon:setAnchorPoint(ccp(0.5, 0.5))
        -- rdIcon:setPosition(280,cellH*0.5)
        -- bg:addChild(rdIcon)
        
        if roleData.unlock==false then
            local ix = G_getPx(rdIcon)
            local iy = G_getPy(rdIcon)
            G_addScale9Sp(bg, ccp(ix, iy), "BlackAlphaBg.png", CCRect(3,3,1,1), CCSizeMake(iconW, iconW),{anchorCcp=ccp(0.5, 0.5)} ) 
            G_addSp(bg, ccp(ix, iy), "ac_lhlj_gift_lock.png", {anchorCcp = ccp(0.5,0.5)})          
        end

        local okFunc = function()
            acLhljBoxVoApi:sockRequest("active.lvlreward", {id = idx+1}, function(data)
                if data.reward then
                    acLhljBoxVoApi:formatData(data.lhljBox)
                    local rewardList = FormatItem(data.reward)
                    G_takeReward(rewardList, nil, true)
                    eventDispatcher:dispatchEvent("LhljBox.message", {type = "box.upgrade"})
                end
                
                self:refreshView()
            end)
        end

        local bx = 435
        local by = cellH*0.5-5
        if info.state == 0 then --没完成
            G_addLb(bg, ccp(bx, by), getlocal("local_war_incomplete"),G_getLS(25,20), { anchorCcp = ccp(0.5, 0.5),fColor=ccc3(0,0,0)})

        elseif info.state == 2 then --领完
            G_addLb(bg, ccp(bx, by), getlocal("activity_hadReward"),G_getLS(25,20), { anchorCcp = ccp(0.5, 0.5),fColor=ccc3(0,0,0)})
        elseif info.state == 1 then --领
            local btn,xx,lb = G_addBtn(bg,self.layerNum,ccp(bx, by),getlocal("daily_scene_get"),"ac_lhlj_gift_btn_green.png","ac_lhlj_gift_btn_green.png",okFunc,{anchorCcp=ccp(0.5,0.5)})
            lb:setColor(ccc3(0,0,0))
            lb:setPositionY(G_getPy(lb)+2)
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

function acLhljCzlbSD:refreshView()
    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acLhljCzlbSD:dispose()
    G_rp("public/acLhlj/acLhlj_ac_gift")
    G_rj("public/acLhlj/ac_lhlj_czlb_bkg.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




