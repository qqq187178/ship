acLhljPlaneSD=newSmallDialog:new()

function acLhljPlaneSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH

    G_ap("public/acLhlj/acLhlj_plane")
    G_ap("public/acLhlj/acLhlj_planeEff1")
    G_ap("public/acLhlj/acLhlj_planeEff2")
    G_ap("public/acLhlj/acLhljImage1")
    G_ap("public/acLhlj/acLhljImage2")
	return nc
end

function acLhljPlaneSD:initOtherParams(params)

end

function acLhljPlaneSD:initContent()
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

    local mw,mh = 576,890
    self.cfg = acLhljBoxVoApi:getCfg()
    local vo = acLhljBoxVoApi:getVo()

    self.curIdx = vo.wing[4] or 1

    local addHs = 20
    if G_isIphone5() == true or G_isIphoneX() == true then
        addHs = 160
    end
    local bg = G_addSp_noPlist(self.bgLayer, "public/acLhlj/ac_lhlj_chapter_boss.png", ccp(G_SW /2,G_SH - addHs), {anchorCcp=ccp(0.5,1)})
    local titleBg = G_addSp(bg,ccp(mw / 2,G_getH(bg) + 4),"ac_lhlj_detail_tbg.png",{anchorCcp = ccp(0.5,1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("ac_lhlj_plane_title"),G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.bg = bg

    
    G_addSp(titleBg,ccp(mw - 50,G_getH(titleBg) - 4),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})

    local conbg = G_addScale9Sp(bg, ccp(mw*0.5, mh-50), "ac_lhlj_content_sc9.png", CCRect(50, 50, 1, 1), CCSizeMake(540,385+40), {anchorCcp = ccp(0.5,1)})
    local topBkg = G_addSp_noPlist(conbg, "public/acLhlj/ac_lhlj_planel_bkg.jpg", ccp(G_getW(conbg)*0.5, G_getH(conbg)-5), {anchorCcp = ccp(0.5, 1)})
    local tvBkg = G_addSp(topBkg,ccp(G_getW(topBkg)*0.5, G_getH(topBkg)),"ac_lhlj_plane_banner.png",{anchorCcp = ccp(0.5,1), childNum=6}) 
    self.topBkg = topBkg

    local function callBack(...)
        return self:eventHandler_mask(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv_mask=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_getW(topBkg), G_getH(topBkg)),nil)
    -- tv_mask:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv_mask:setPosition(ccp(0,0))
    topBkg:addChild(tv_mask)
    tv_mask:setMaxDisToBottomOrTop(0)

    -- 顶部飞机滑动条
    local planeList
    local planeIconW = 90
    local planeDataTb = lhljBoxCfg.wingtype
    local tvW = G_getW(tvBkg)-28
    planeList = G_createTableView(CCSizeMake(tvW, G_getH(tvBkg)), 1, function (idx, cellNum)
        return CCSizeMake((planeIconW+18)*#planeDataTb, G_getH(tvBkg))
    end, function(cell, cellSize, idx, cellNum)
        
        for k, v in pairs(planeDataTb) do
            local sx = (k-1)*(planeIconW+18)
            local planeInfo = acLhljBoxVoApi:getPlaneInfoTbByIdx()
            local planeBkgSp = G_addSp(cell, ccp(sx, G_getH(tvBkg)*0.5), "lhlj_item_bkg"..planeInfo.quality..".png", {anchorCcp = ccp(0, 0.5), scale = 1,childNum=4, layerNum=self.layerNum, touchNum=3, callFun = function ()
                    if planeList and planeList:getScrollEnable() == true and planeList:getIsScrolled() == false then
                        self.curIdx = k
                        self:refreshView()
                        self:playPlaneEff()
                    end
            end})

            local planeSp = G_addSp(planeBkgSp, G_getC(planeBkgSp), acLhljBoxVoApi:getPlaneIconById(k), {anchorCcp = Anchor.MiddleCenter})
            planeSp:setScale(math.min(G_getW(planeBkgSp)/G_getW(planeSp), G_getH(planeBkgSp)/G_getH(planeSp)))
            if acLhljBoxVoApi:isAirshipUnlock(k)==false then
                G_addScale9Sp(planeBkgSp, ccp(0,0), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_getW(planeBkgSp), G_getH(planeBkgSp)), {opacity=180, anchorCcp = ccp(0,0), childNum = 5})
            end
            if self.curIdx==k then
                G_addSp(planeBkgSp, G_getC(planeBkgSp), "ac_lhlj_plane_select.png", {anchorCcp = Anchor.MiddleCenter, childNum=6})
            end
            -- local lvStr = "LV."..acLhljBoxVoApi:getPlaneInfoTbByIdx().lv
            -- local lv_bg = G_addSp(planeBkgSp,ccp(G_getW(planeBkgSp), 0),"ac_lhlj_naval_lbg.png",{anchorCcp = ccp(1,0)})
            -- local trb = G_addBMLb(lv_bg,ccp(G_getW(lv_bg)-2,G_getH(lv_bg)*0.5),lvStr, G_LhljShipNumFontSrc, 16, {anchorCcp = ccp(1, 0.5)})
        end

    end, true)
    planeList:setPosition(14,0)
    planeList:setMaxDisToBottomOrTop(80)
    planeList:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    tvBkg:addChild(planeList)
    self.planeListTv = planeList

    local recordPoint = planeList:getRecordPoint()
    local maxX = -(#planeDataTb)*(planeIconW+18)+tvW
    recordPoint.x = math.max(-(self.curIdx-1)*(planeIconW+18), maxX)
    planeList:recoverToRecordPoint(recordPoint)

    G_addInfoBtn_lhlj(topBkg, self.layerNum, ccp(G_getW(tvBkg)-20, G_getPy(tvBkg)-G_getH(tvBkg)-20), 3, "ac_lhlj_plane_info", {}) 

    -- 等级
    local lv_bg = G_addSp(topBkg,ccp(G_getW(topBkg), 0),"ac_lhlj_naval_lbg.png",{anchorCcp = ccp(1,0)})
    self.lvLb = G_addBMLb(lv_bg,ccp(G_getW(lv_bg)-2,G_getH(lv_bg)*0.5),"", G_LhljShipNumFontSrc, 16, {anchorCcp = ccp(1, 0.5)})

    -- 说明
    local descBkg = G_addSp(conbg,ccp(G_getW(topBkg)*0.5+6, 10),"ac_lhlj_plane_desc_bkg.png",{anchorCcp = ccp(0.5,0)})
    self.sxLb = G_addLb(descBkg, ccp(G_getW(descBkg)*0.19, G_getH(descBkg)*0.5), "", G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(22,111,156)} )
    self.nameLb = G_addLb(descBkg, ccp(G_getW(descBkg)*0.7, G_getH(descBkg)*0.5), "", G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(22,111,156)} )

    -- 属性
    local sxBkg = G_addSp(bg,ccp(20,G_getPy(conbg)-G_getH(conbg)-5),"ac_lhlj_plane_desc_bkg2.png",{anchorCcp = ccp(0,1)})
    G_addWrapLb(sxBkg,ccp(50, G_getH(sxBkg)*0.5),getlocal("current_level_2") ,G_getLS(18,16),G_getW(sxBkg), {bold = true,fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})
    G_addWrapLb(sxBkg,ccp(320, G_getH(sxBkg)*0.5),getlocal("nextLevelStr")  ,G_getLS(18,16),G_getW(sxBkg), {bold = true,fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})


    self.tvDataTb = {}
    self.planeSxTb = acLhljBoxVoApi:getPlaneSxTbByIdx(self.curIdx)
    self.tvW = G_getW(tvBkg)
    local tvH = 200
    local tvX = 25
    local tvY = 160
    G_addScale9Sp(self.bg, ccp(tvX, tvY), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(250,tvH), { anchorCcp = ccp(0,0)})
    G_addScale9Sp(self.bg, ccp(292, tvY), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(250,tvH), { anchorCcp = ccp(0,0)})
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.tvW, tvH),nil)
    self.tv:setPosition(ccp(tvX, tvY))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.bg:addChild(self.tv)


    self:refreshView()
    self:playPlaneEff()
end

function acLhljPlaneSD:eventHandler(handler,fn,idx,cel)
    local mW = self.tvW
    local mH = G_getLS(36, 66)
    if fn=="numberOfCellsInTableView" then
        return #self.planeSxTb
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(mW,mH)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellData  =  self.planeSxTb[idx+1]
        if cellData then
            local fColor = ccc3(37,57,64)
            local line1 = G_addScale9Sp(cell, ccp(0,0), "ac_lhlj_plane_line.png", CCRect(5,5, 1, 1), CCSizeMake(229,mH), {anchorCcp = ccp(0,0)})
            G_addWrapLb(line1,ccp(15,mH*0.5),getlocal(string.format("crazytank_property_%s", cellData.sx), {cellData.pos}),G_getLS(16,14),135, {fColor = ccc3(37,57,64),anchorCcp=ccp(0,0.5), lbType="left"})
            G_addWrapLb(line1,ccp(G_getW(line1)+10,mH*0.5),"+ "..(cellData.sx=="fight" and cellData.curValue or string.format("%.2f%%", cellData.curValue * 100)),G_getLS(16,14),80, {fColor = fColor,anchorCcp=ccp(1,0.5), lbType="right"})

            local line2 = G_addScale9Sp(cell, ccp(265,0), "ac_lhlj_plane_line.png", CCRect(5,5, 1, 1), CCSizeMake(229,mH), {anchorCcp = ccp(0,0)})
            G_addWrapLb(line2,ccp(15,mH*0.5), getlocal(string.format("crazytank_property_%s", cellData.sx), {cellData.pos}),G_getLS(16,14),135, {fColor = ccc3(37,57,64),anchorCcp=ccp(0,0.5), lbType="left"})
            G_addWrapLb(line2,ccp(G_getW(line2)+10,mH*0.5),"+ "..(cellData.sx=="fight" and cellData.nextValue or string.format("%.2f%%", cellData.isUp and cellData.nextValue*100 or cellData.curValue*100)),G_getLS(16,14),80, {fColor = cellData.isUp and G_ColorEquipBlue or fColor,anchorCcp=ccp(1,0.5), lbType="right"})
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

function acLhljPlaneSD:playPlaneEff()
    if self.planeEffBkg2 then
        self.planeEffBkg2:stopAllActions()
        self.planeEffBkg2:removeFromParentAndCleanup(true)
        self.planeEffBkg2 = nil
    end
    self.planeEffBkg2 = G_addSp_noPlist(self.planeEffBkg, "public/acLhlj/ac_lhlj_planel_bkg.jpg", ccp(0,0), {anchorCcp = ccp(0,0)})
    self.planeEffBkg2:setOpacity(0)
    local bh = G_getH(self.topBkg)
    local typeTb = {2,3,3,3,1,1,2,1}
    local ax = (640-528)*0.5
    local ay = -120
    local posTb = {
        {ccp(315-ax, bh-145-ay),ccp(315-ax,bh-230-ay),ccp(315-ax,bh-325-ay)},
        {ccp(180-ax, bh-130-ay),ccp(230-ax,bh-220-ay),ccp(310-ax,bh-350-ay)},
        {ccp(70-ax, bh-125-ay),ccp(165-ax,bh-200-ay),ccp(345-ax,bh-330-ay)},
    }
    local scaleTb = {
        {0.2, 0.5, 1},
        {0.15, 0.4, 1},
        {0.15, 0.45, 1},
    }
    local idxTb={"a", "b", "c"}
    local planeType = typeTb[self.curIdx]
    local planeSp = G_addSp(self.planeEffBkg2,G_getC(self.planeEffBkg2),"ac_lhlj_plane_img" ..self.curIdx .. ".png",{anchorCcp = ccp(0.5,0.5), childNum=100})
    planeSp:setPosition(posTb[planeType][1])
    planeSp:setScale(scaleTb[planeType][1])

    local moveTo1 = CCMoveTo:create(0.3, posTb[planeType][2]);
    local moveTo2 = CCMoveTo:create(0.2, posTb[planeType][3]);
    print("dlsfjdslfjdls", self.curIdx)
    if self.curIdx==1 or self.curIdx==7 then
        moveTo2 = CCMoveTo:create(0.2, ccp(posTb[planeType][3].x, posTb[planeType][3].y+40));
    end
    local acArr1=CCArray:create()
    acArr1:addObject(moveTo1)
    acArr1:addObject(moveTo2)
    local seq1=CCSequence:create(acArr1)
    planeSp:runAction(seq1)

    local function callFun()
        G_addOneEff(self.planeEffBkg2, ccp(0,0), 10, "lhlj_plane_eff_"..idxTb[planeType].."_qlb", {anchorCcp=ccp(0,0), blendInfo={GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA}})
    end

    local scaleTo1=CCScaleTo:create(0.3, scaleTb[planeType][2])
    local scaleTo2=CCScaleTo:create(0.2, scaleTb[planeType][3])
    local indexCallBack = CCCallFunc:create(callFun)
    local acArr2=CCArray:create()
    acArr2:addObject(scaleTo1)
    acArr2:addObject(scaleTo2)
    acArr2:addObject(indexCallBack)
    local seq2=CCSequence:create(acArr2)
    planeSp:runAction(seq2)
    G_addOneEff(self.planeEffBkg2, ccp(planeType==3 and 30 or 0,0), 15, "lhlj_plane_eff_"..idxTb[planeType].."_dd", {anchorCcp=ccp(0,0), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
    G_addOneEff(self.planeEffBkg2, ccp(0,0), 5, "lhlj_plane_eff_"..idxTb[planeType].."_qla", {anchorCcp=ccp(0,0), isOne=true, blendInfo={GL_SRC_ALPHA, GL_ONE}})
end

function acLhljPlaneSD:eventHandler_mask(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(G_getW(self.topBkg), G_getH(self.topBkg))
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease() 

        if self.planeEffBkg then
            self.planeEffBkg:removeFromParentAndCleanup(true)
            self.planeEffBkg = nil
        end
        self.planeEffBkg = G_addSp_noPlist(cell, "public/acLhlj/ac_lhlj_planel_bkg.jpg", ccp(0,0), {anchorCcp = ccp(0,0)})
        self.planeEffBkg:setOpacity(0)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
       
    end
end

function acLhljPlaneSD:refreshView()
    local curPlaneInfo = acLhljBoxVoApi:getPlaneInfoTbByIdx()

    local recordPoint = self.planeListTv:getRecordPoint()
    self.planeListTv:reloadData()
    self.planeListTv:recoverToRecordPoint(recordPoint)

    local nameStr,nameColor = acLhljBoxVoApi:getPlaneNameAndColor(self.curIdx)
    self.sxLb:setString(acLhljBoxVoApi:getPlaneExtraStr(self.curIdx))
    self.nameLb:setString(nameStr)
    self.nameLb:setColor(nameColor)
    self.lvLb:setString("lv"..curPlaneInfo.lv)

    self.planeSxTb = acLhljBoxVoApi:getPlaneSxTbByIdx(self.curIdx)
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)

    self:refreshBtnNode()

    eventDispatcher:dispatchEvent("LhljBox.message", {type = "refreshOneShip", index = 7})
end

function acLhljPlaneSD:refreshBtnNode()
    if self.btnNode and G_isNull(self.btnNode) == false then
        self.btnNode:removeAllChildrenWithCleanup(true)
        self.btnNode = nil
    end

    self.btnNode = CCNode:create()
    self.btnNode:setAnchorPoint(ccp(0, 0))
    self.btnNode:setPosition(ccp(0, 0))
    self.btnNode:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bg:addChild(self.btnNode, 2)
    local bw = G_getW(self.bg)
    local bh = G_getH(self.bg)

    local function drawHandler(tag, obj)
        if G_checkClickEnable() == false then
            do
                return
            end
        end
        PlayEffect(audioCfg.mouseClick)

        
    end

    local planeInfo = acLhljBoxVoApi:getPlaneInfoTbByIdx()
    local advanceLv, level, subLv, needLv = acLhljBoxVoApi:getAirshipAdvanceLevelInfo()
    local state = acLhljBoxVoApi:getAirshipUpgradeStatus()
    local vo = acLhljBoxVoApi:getVo()
    local cfg = acLhljBoxVoApi:getCfg()

    local isLock = acLhljBoxVoApi:isAirshipUnlock(self.curIdx)==false
    local upBtn = nil
    local upBtnX = bw*0.5
    local upBtnY = 60

    local progressBar = nil
    local expprogressBg = nil
    if state==1 or state==2 then
        --升级经验信息
        expprogressBg = G_addSp(self.btnNode, ccp(bw*0.5, 135), "ac_lhlj_plane_proBkg.png", {anchorCcp = Anchor.MiddleCenter})

        local exprogressTimer = AddProgramTimer(expprogressBg, ccp(0, 0), 24, 25, string.format("%d/%d", 0, 0), nil, "ac_lhlj_plane_pro.png", 26, nil, nil, nil, nil, 18)
        exprogressTimer:setAnchorPoint(Anchor.MiddleCenter)
        exprogressTimer:setPosition(getCenterPoint(expprogressBg))
        exprogressTimer:setPercentage(0)

        local exprogressLb = tolua.cast(exprogressTimer:getChildByTag(25), "CCLabelTTF")
        local _, curExp, needExp = acLhljBoxVoApi:getAirshipLevel(vo.wing[2] or 0)
        exprogressTimer:setPercentage(curExp / needExp * 100)
        exprogressLb:setString(string.format("%d/%d", curExp, needExp))

        progressBar = exprogressTimer
    end

    if isLock==true then
        local costGemNum = lhljBoxCfg.wingtype[self.curIdx].cost.gems
        local rightBtnX = bw*0.5
        local function buyBtnFun()
            if costGemNum > acLhljBoxVoApi:getResourceNum("gems") then
                G_showTipsDialog(getlocal("backstage25128"))
                return
            end
            acLhljBoxVoApi:sockRequest("wing.buy", {id = self.curIdx}, function (...)
                    acLhljBoxVoApi:consumeRes("gems", costGemNum)
                    eventDispatcher:dispatchEvent("shipFormation.ChangeGem", {type = "changeProp"})
                    self:refreshView()
                end)
        end
        local drawBtn = G_addBtn(self.btnNode, self.layerNum, ccp(rightBtnX, upBtnY), getlocal("buy"), "ac_lhlj_btn_yellow.png", "ac_lhlj_btn_yellow.png", buyBtnFun, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=7, tag=i, scale=0.9, fsize=G_getLS(20, 18)/0.9, lbTag=111})
        local btnLb = tolua.cast(drawBtn:getChildByTag(111),"CCLabelTTF")
        if btnLb then
            btnLb:setColor(ccc3(51, 51, 51))
        end

        -- 钻石
        local iconW = 40
        local gem = FormatItem({u={{gems=1, extend="lhlj"}}})[1]
        local icon2 = G_getItemIcon(gem,iconW,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
        -- icon2:setOpacity(0)
        icon2:setTouchPriority(-(self.layerNum-1)*20-3)
        icon2:setAnchorPoint(ccp(1, 0.5))
        icon2:setPosition(rightBtnX-2, upBtnY+42)
        self.btnNode:addChild(icon2)
        local gemLb = G_addLb(self.btnNode, ccp(rightBtnX+2, upBtnY+42), costGemNum, 20, {anchorCcp = ccp(0, 0.5), fColor=ccc3(0,0,0)})
        if costGemNum > acLhljBoxVoApi:getResourceNum("gems") then
            gemLb:setColor(G_ColorRed)
        end
    elseif vo.wing[4] and self.curIdx~=vo.wing[4] then
        local function useFun()
            acLhljBoxVoApi:sockRequest("wing.use", {id=self.curIdx}, function (...)
                self:refreshView()
            end)
        end
        local drawBtn = G_addBtn(self.btnNode, self.layerNum, ccp(upBtnX, upBtnY), getlocal("use"), "ac_lhlj_btn_blue.png", "ac_lhlj_btn_blue.png", useFun, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=7, tag=i, scale=0.9, fsize=G_getLS(20, 18)/0.9, lbTag=111})
        local btnLb = tolua.cast(drawBtn:getChildByTag(111),"CCLabelTTF")
        if btnLb then
            btnLb:setColor(ccc3(51, 51, 51))
        end
    elseif state==2 then
        expprogressBg:setVisible(false)
        local function jinJieFun()
            local advanceLv = vo.wing[1] or 1
            local costCfg = cfg.wingsj[advanceLv+1]
            if costCfg.cost then
                local p6cost = costCfg.cost.p6
                local r6Num = acLhljBoxVoApi:getResourceNum("p6")
                if p6cost > r6Num then
                    G_showTipsDialog(getlocal("resourcelimit"))
                    do return end
                end
            end

            acLhljBoxVoApi:sockRequest("wing.advance", {}, function (...)
                self:refreshView()
            end)
        end
        local drawBtn = G_addBtn(self.btnNode, self.layerNum, ccp(upBtnX, upBtnY), getlocal("super_weapon_lvUp"), "ac_lhlj_btn_blue.png", "ac_lhlj_btn_blue.png", jinJieFun, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=7, tag=i, scale=0.9, fsize=G_getLS(20, 18)/0.9, lbTag=111})
        local btnLb = tolua.cast(drawBtn:getChildByTag(111),"CCLabelTTF")
        if btnLb then
            btnLb:setColor(ccc3(51, 51, 51))
        end
        
        local sx = upBtnX - 35
        local costCfg = lhljBoxCfg.wingsj[advanceLv+1]


        local costItem = FormatItem({lhlj={{p6=1}}})[1]
        local p6Sp = G_getItemIcon(costItem,35,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
        -- p6Sp:setOpacity(0)
        p6Sp:setTouchPriority(-(self.layerNum-1)*20-3)
        p6Sp:setAnchorPoint(ccp(0, 0.5))
        -- p6Sp:setPosition(sx-10, upBtnY+42)
        self.btnNode:addChild(p6Sp)

        local r6Num = acLhljBoxVoApi:getResourceNum("p6")
        -- local p6Sp = G_addSp(self.btnNode, ccp(sx, upBtnY+42), "ac_lhlj_item_p6.png", {anchorCcp = Anchor.MiddleLeft, scale = 0.35})
        local p6Lb = G_addLb(self.btnNode, ccp(sx+40, upBtnY+42), costCfg.cost.p6.."/"..r6Num, 20, {anchorCcp = ccp(0, 0.5), fColor=ccc3(0,0,0)})

        local tw = 35 + 60
        local mx = sx - tw * 0.5 +20
        p6Sp:setPosition(mx, upBtnY+42)
        p6Lb:setPosition(mx+60, upBtnY+42)

        if costCfg.cost.p6 > r6Num then
            p6Lb:setColor(G_ColorRed)
        end

        upBtn = drawBtn
    elseif state==1 then

        local costCfg = lhljBoxCfg.winglvup[advanceLv]
        local function levelUpFun()
            local advanceLv = vo.wing[1] or 1
            local costCfg = cfg.winglvup[advanceLv]
            local r2cost, p5cost = costCfg.p2, costCfg.p5
            local r2Num, r5Num = acLhljBoxVoApi:getResourceNum("p2"), acLhljBoxVoApi:getResourceNum("p5")
            if r2cost > r2Num or p5cost > r5Num then
                G_showTipsDialog(getlocal("resourcelimit"))
                do return end
            end

            acLhljBoxVoApi:sockRequest("wing.upgrade", {}, function (data)
                acLhljBoxVoApi:consumeRes("p2", costCfg.p2)
                eventDispatcher:dispatchEvent("shipFormation.ChangeGem", {type = "changeProp"})

                if progressBar and  G_isNull(progressBar) == false then
       
                    local _, curExp, needExp = acLhljBoxVoApi:getAirshipLevel(vo.wing[2] or 0)
                    local perNum = curExp / needExp * 100
                    local barSeqArr = CCArray:create()
                    local indexCallBack = CCCallFunc:create(function()
                        self:refreshView()
                    end)
                    barSeqArr:addObject(CCProgressFromTo:create(0.5, progressBar:getPercentage(), perNum))
                    barSeqArr:addObject(indexCallBack)
                    if progressBar:getPercentage()<perNum then
                        progressBar:runAction(CCSequence:create(barSeqArr))
                    else
                        self:refreshView()
                    end
                else
                    self:refreshView()
                end
            end)
        end
        local drawBtn = G_addBtn(self.btnNode, self.layerNum, ccp(upBtnX, upBtnY), getlocal("tendertech_tech"), "ac_lhlj_btn_blue.png", "ac_lhlj_btn_blue.png", levelUpFun, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=7, tag=i, scale=0.9, fsize=G_getLS(20, 18)/0.9, lbTag=111})
        local btnLb = tolua.cast(drawBtn:getChildByTag(111),"CCLabelTTF")
        if btnLb then
            btnLb:setColor(ccc3(51, 51, 51))
        end

        local sx = upBtnX - 80
        local costItem = FormatItem({lhlj={{p2=1}}})[1]
        local r2Num, r5Num = acLhljBoxVoApi:getResourceNum("p2"), acLhljBoxVoApi:getResourceNum("p5")
        local p2Sp = G_getItemIcon(costItem,35,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
        -- p2Sp:setOpacity(0)
        p2Sp:setTouchPriority(-(self.layerNum-1)*20-3)
        p2Sp:setAnchorPoint(ccp(0, 0.5))
        self.btnNode:addChild(p2Sp)
        -- local r2Sp = G_addSp(self.btnNode, ccp(sx, upBtnY+42), "ac_lhlj_item_p2.png", {anchorCcp = Anchor.MiddleLeft, scale = 0.4})
        local r2Lb = G_addLb(self.btnNode, ccp(sx-3, upBtnY+42), costCfg.p2.."/"..r2Num, 20, {anchorCcp = ccp(0, 0.5), fColor=ccc3(0,0,0)})

        sx = upBtnX
        local costItem = FormatItem({lhlj={{p5=1}}})[1]
        local p5Sp = G_getItemIcon(costItem,35,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
        -- p5Sp:setOpacity(0)
        p5Sp:setTouchPriority(-(self.layerNum-1)*20-3)
        p5Sp:setAnchorPoint(ccp(0, 0.5))
        self.btnNode:addChild(p5Sp)
        -- local r5Sp = G_addSp(self.btnNode, ccp(sx, upBtnY+42), "ac_lhlj_item_p5.png", {anchorCcp = Anchor.MiddleLeft, scale = 0.4})
        local r5Lb = G_addLb(self.btnNode, ccp(sx+3, upBtnY+42), costCfg.p5.."/"..r5Num, 20, {anchorCcp = ccp(0, 0.5), fColor=ccc3(0,0,0)})

        local tw = G_getW(r2Lb) + G_getW(r5Lb) + 120
        local mx = sx - tw * 0.5
        p2Sp:setPosition(mx, upBtnY+42)
        r2Lb:setPosition(mx+35, upBtnY+42)
        p5Sp:setPosition(mx+35+G_getW(r2Lb), upBtnY+42)
        r5Lb:setPosition(mx+35+G_getW(r2Lb)+35, upBtnY+42)


        if costCfg.p2 > r2Num then
            r2Lb:setColor(G_ColorRed)
        end
        if costCfg.p5 > r5Num then
            r5Lb:setColor(G_ColorRed)
        end

        upBtn = drawBtn
    end
end

function acLhljPlaneSD:dispose()
    G_rp("public/acLhlj/acLhlj_plane")
    G_rp("public/acLhlj/acLhljImage1")
    G_rp("public/acLhlj/acLhljImage2")
    G_rp("public/acLhlj/acLhlj_planeEff1")
    G_rp("public/acLhlj/acLhlj_planeEff2")
    G_rj("public/acLhlj/ac_lhlj_chapter_boss.png")
    G_rj("public/acLhlj/ac_lhlj_planel_bkg.jpg")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




