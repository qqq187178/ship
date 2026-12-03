acLhljBoxAuto=newSmallDialog:new()

function acLhljBoxAuto:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    self.isSel = false
	return nc
end

function acLhljBoxAuto:initOtherParams(params)

end

function acLhljBoxAuto:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    self.auto = acLhljBoxVoApi:getTreasureBoxAutoLotterySettings()
    --做一下修正
    self.auto.eq = self.auto.eq < 3 and 3 or self.auto.eq

    self.auto.ew = 1

    if self.auto.tz then
        self.isSel = self.auto.tz == 1
    end


    local offsexY = -11.5

    local mw,mh = 553,529

    self.vo = acLhljBoxVoApi:getVo()

    local bg = G_addSp_noPlist(self.bgLayer, "public/acLhlj/ac_lhlj_auto_bg.png", ccp(G_SW /2,G_SH - 280), {anchorCcp=ccp(0.5,1)})
    -- local titleBg = G_addSp(bg,ccp(mw / 2,G_getH(bg) + 4),"ac_lhlj_detail_tbg2.png",{anchorCcp = ccp(0.5,1)})
    local tlb = G_addWrapLb(bg,ccp(330,G_getH(bg)  - 125),getlocal("ac_lhlj_boxautolottery"),G_getLS(20,18),G_getW(bg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})
    
    local closeFunc = function()
        acLhljBoxVoApi:setTreasureBoxAutoLotterySettings(self.auto)
        self:close()
    end

    G_addSp(bg,ccp(mw - 14,G_getH(bg)  - 111),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})
    
    -- local topblack = G_addScale9Sp(bg, ccp(mw / 2,mh - 58), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(415,60), { anchorCcp = ccp(0.5,1)})
    
    -- local sjzs = G_addSp(bg,ccp(mw / 2,mh - 52),"ac_lhlj_auto_sjzs.png",{anchorCcp = ccp(0.5,1)})

    -- local zbcl_lb = G_addWrapLb(topblack,ccp(11,G_getH(topblack) / 2),getlocal("crazytank_equipswitch"),G_getLS(18,16),300, {bold = true,fColor = ccc3(37,57,64),anchorCcp=ccp(0,0.5), lbType="left"})

    -- local add_btn = G_addSp(topblack,ccp(G_getW(topblack) - 7,G_getH(topblack) / 2),"ac_lhlj_btn_green.png",{scale = 0.6,anchorCcp=ccp(1,0.5)})
    -- local add_title = G_addWrapLb(add_btn,getCenterPoint(add_btn),getlocal("ac_zhp_sale_btn2"),20 / 0.6,190, {fColor = ccc3(52,39,24),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})

    -- local sjzs2 = G_addSp(bg,ccp(mw / 2,mh - 156 + offsexY),"ac_lhlj_auto_sjzs.png",{scaleY = 1.6,anchorCcp = ccp(0.5,1)})

    local midblack = G_addScale9Sp(bg, ccp(mw / 2 + 25,mh - 162 + offsexY), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(415,47), {opacity = 0, anchorCcp = ccp(0.5,1)})

    --品质筛选框

    local eqSelectIdx = 1
    local eqTextList, eqValueList = {}, {8,7, 6, 5, 4, 3}
    local qualityColorTb = {}
    for k, v in pairs(eqValueList) do
        table.insert(eqTextList, getlocal(string.format("ac_lhlj_quality%d_option", v)))
        if self.auto.eq == v then
            eqSelectIdx = k
        end
        -- table.insert(qualityColorTb, acLhljBoxVoApi.ecolor[v])
        table.insert(qualityColorTb, ccc3(0,0,0))
    end

    local qualityDropdownShow = false
    local qualityOptBtn, qualityOptArrowSp, qualitySelectedLb

    local qualityFunc = function()
        qualityDropdownShow = true
        qualityOptArrowSp:setFlipY(not qualityDropdownShow)
        local x, y = G_getSpriteWorldPosAndSize(qualityOptBtn, 1)
        local dropdownLayer = self:createDropdownList(eqTextList, eqSelectIdx, CCSizeMake(243, 35), ccp(x, y), function (selectIdx)
            qualityDropdownShow = false
            if selectIdx then
                self.auto.eq = eqValueList[selectIdx]
                qualitySelectedLb:setString(eqTextList[selectIdx])

                eqSelectIdx = selectIdx
            end
            qualityOptArrowSp:setFlipY(not qualityDropdownShow)

        end, self.layerNum + 1, qualityColorTb)
    end

     --品质选项
     
     qualityOptBtn = G_addScale9Sp2(midblack, ccp(G_getW(midblack) - 7, 47 / 2), "ac_lhlj_white_sc9.png", CCRect(12, 12, 1, 1), CCSizeMake(243, 35), {anchorCcp = ccp(1,0.5), opacity = 255, noWait=true, clickWait=true, callFun = qualityFunc,priority = -(self.layerNum - 1) * 20 - 4})
 
     local QualityOptShowBtnSp = G_addScale9Sp(qualityOptBtn, getCenterPoint(qualityOptBtn), "ac_lhlj_white_sc9.png", CCRect(7, 7, 2, 2), CCSizeMake(243, 35), {anchorCcp = ccp(0.5,0.5)})
 
     qualitySelectedLb = G_addLb(qualityOptBtn, ccp(10, G_getH(qualityOptBtn) * 0.5), eqTextList[eqSelectIdx], G_getLS(22, 18), {fColor = ccc3(66,169,118),anchorCcp = Anchor.MiddleLeft})
     qualityOptArrowSp = G_addSp(qualityOptBtn, ccp(G_getW(qualityOptBtn) - 30, G_getH(qualityOptBtn) * 0.5), "ac_lhlj_auto_sj.png", {flipY = true,anchorCcp = Anchor.MiddleCenter})

    local zbpz_lb = G_addWrapLb(midblack,ccp(11,G_getH(midblack) / 2),getlocal("ac_lhlj_equipquality"),G_getLS(18,16),300, {bold = true,fColor = ccc3(37,57,64),anchorCcp=ccp(0,0.5), lbType="left"})

    local downblack = G_addScale9Sp(bg, ccp(mw / 2 + 25,mh - 216 + offsexY), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(415,47), { opacity = 0, anchorCcp = ccp(0.5,1)})

    local kqbx_lb = G_addWrapLb(downblack,ccp(11,G_getH(downblack) / 2),getlocal("ac_lhlj_openboxnum"),G_getLS(18,16),150, {bold = true,fColor = ccc3(37,57,64),anchorCcp=ccp(0,0.5), lbType="left"})

    --开启宝箱数量
    local boxnumList = {}
    local boxnum = #acLhljBoxVoApi:getCfg().kbt
    for k = boxnum, 1, -1 do
        table.insert(boxnumList, k)
    end
    local boxnumSelectIdx = #boxnumList - self.auto.bn + 1
    local boxnumDropdownShow = false
    local boxnumOptBtn, boxnumOptArrowSp, boxnumSelectedLb
    boxnumOptBtn = G_addScale9Sp2(downblack, ccp(G_getW(downblack) - 7, 47 / 2), "ac_lhlj_white_sc9.png", CCRect(7, 7, 2, 2), CCSizeMake(243, 35), {anchorCcp = ccp(1,0.5), clickWait=true,noWait =true, callFun = function (...)

        boxnumDropdownShow = true
        boxnumOptArrowSp:setFlipY(not boxnumDropdownShow)

        local x, y = G_getSpriteWorldPosAndSize(boxnumOptBtn, 1)
        local dropdownLayer = self:createDropdownList(boxnumList, boxnumSelectIdx, CCSizeMake(243, 35), ccp(x, y), function (selectIdx)

            boxnumDropdownShow = false

            if selectIdx then
                self.vo = acLhljBoxVoApi:getVo()
                local kbt = acLhljBoxVoApi:getCfg().kbt
                local bn = boxnumList[selectIdx]
                local arr = {28,27,26,25,24}
                if not acLhljBoxVoApi:checkFuncOpen(arr[selectIdx]) then  -- +17 是因为配置里是从18开始的 没有别的意义
                    do return end
                    -- G_showTipsDialog(getlocal("crazytank_boxnumlvlimit", {kbt[bn]}))
                else
                    self.auto.bn = bn
                    boxnumSelectedLb:setString(bn)
                    boxnumSelectIdx = selectIdx
                end
                -- if self.vo.boxlv < kbt[bn] then
                --     G_showTipsDialog(getlocal("crazytank_boxnumlvlimit", {kbt[bn]}))
                -- else
                    -- self.auto.bn = bn
                    -- boxnumSelectedLb:setString(bn)
                    -- boxnumSelectIdx = selectIdx
                -- end
            end
            boxnumOptArrowSp:setFlipY(not boxnumDropdownShow)

        end, self.layerNum + 1)

    end, priority = -(self.layerNum - 1) * 20 - 4})

    boxnumSelectedLb = G_addLb(boxnumOptBtn, ccp(10, G_getH(boxnumOptBtn) * 0.5), boxnumList[boxnumSelectIdx], G_getLS(22, 18), {fColor = ccc3(66,169,118),anchorCcp = Anchor.MiddleLeft})
    boxnumOptArrowSp = G_addSp(boxnumOptBtn, ccp(G_getW(boxnumOptBtn) - 30, G_getH(boxnumOptBtn) * 0.5), "ac_lhlj_auto_sj.png", {flipY = true,anchorCcp = Anchor.MiddleCenter})

    local tips = G_addWrapLb(bg,ccp(mw / 2 + 10,mh - 329),getlocal("crazytank_multiopenrule"),G_getLS(18,16),mw - 40, {bold = true,fColor = ccc3(255,137,28),anchorCcp=ccp(0.5,0.5), lbType="center"})
    
    local function callFun(p1,p2,idx)
        self.isSel = not self.isSel
        self.sp_sel:setVisible(self.isSel)
        self.auto.tz = self.isSel and 1 or 0
    end
    local node = G_addNode(bg, ccp(mw / 2, mh - 372), {anchorCcp=ccp(0.5,0.5)})
    local sp_sel = G_addSp(node,ccp(0,0),"ac_lhlj_auto_sel_f.png",{layerNum = self.layerNum,callFun = callFun,anchorCcp = ccp(0,0.5)})
    local sp_sel2 = G_addSp(sp_sel,getCenterPoint(sp_sel),"ac_lhlj_auto_sel1.png",{anchorCcp = ccp(0.5,0.5)})
    local lb_sel = G_addLb(node,ccp(G_getPx(sp_sel) + G_getW(sp_sel,true) + 12,0),getlocal("crazytank_pkpropstop"),G_getLS(18,16),{fColor = ccc3(37,57,64),anchorCcp=ccp(0,0.5)})
    node:setContentSize(CCSizeMake(G_getW(sp_sel) + G_getW(lb_sel),1))
    node:setPositionX(mw / 2)
    self.sp_sel = sp_sel2
    self.sp_sel:setVisible(self.isSel)

    local openFunc = function()
        if self.auto.tz == 1 then
            local p1num, p1max = acLhljBoxVoApi:getResourceNum("p4"), acLhljBoxVoApi:getpkpropMax()
            if p1num >= p1max then --委托挑战券数量已达上限
                G_showTipsDialog(getlocal("crazytank_pkpropfull"))
                return
            end
        end
        acLhljBoxVoApi:setTreasureBoxAutoLotterySettings(self.auto)
        eventDispatcher:dispatchEvent("LhljBox.message", {type = "autolottery"})
        self:close()
    end
    local open_btn = G_addSp(bg,ccp(mw / 2,54),"ac_lhlj_btn_blue.png",{callFun = openFunc,layerNum =self.layerNum,anchorCcp=ccp(0.5,0)})
    local open_title = G_addWrapLb(open_btn,getCenterPoint(open_btn),getlocal("goStr2"),G_getLS(22,20),190, {fColor = ccc3(52,39,24),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})

    -- --一键开箱奖励  暂留
    -- local openRewardFunc = function()

    -- end
    -- local reward_btn = G_addSp(bg,ccp(mw / 2,36),"ac_lhlj_btn_blue.png",{callFun = openRewardFunc,layerNum =self.layerNum,anchorCcp=ccp(0.5,0)})
    -- local reward_title = G_addWrapLb(reward_btn,getCenterPoint(reward_btn),getlocal("goStr2"),G_getLS(22,20),190, {fColor = ccc3(52,39,24),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
end



function acLhljBoxAuto:createDropdownList(optionList, selectIdx, size, pos, onSelectedCallback, layerNum, optionColor)
    local dropdownLayer = CCLayer:create()

    local num = #optionList
    local maxshow = 7
    local tvHeight = num * size.height
    if maxshow < num then
        tvHeight = maxshow * size.height + 20
    end
    local tvContentHeight = num * size.height

    local priority = -(layerNum - 1) * 20 - 3

    local kuangSp = G_addScale9Sp(dropdownLayer,ccp(pos.x,pos.y - tvHeight), "ac_lhlj_auto_zklb.png", CCRect(16, 16, 1, 1), CCSizeMake(size.width, tvHeight + 6), {anchorCcp = Anchor.LowerLeft})

    local dropdownListTv = G_createTableView(CCSizeMake(size.width, tvHeight), num, function ()
        return CCSizeMake(size.width, size.height)
    end, function (cell, cellSize, idx, cellNum)

        local pic, rect, targetTint, startTint = "ac_lhlj_black_sc9.png", CCRect(5, 5, 2, 2), 0, 0
        if selectIdx == (idx + 1) then
            pic, rect, targetTint, startTint = "ac_lhlj_auto_sel2.png", CCRect(7, 7, 2, 2), 255, 255
        end

        local menuItem

        menuItem = G_addScale9Sp2(cell, ccp(size.width * 0.5, size.height * 0.5), pic, rect, CCSizeMake(size.width, size.height), {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)

            local arr = CCArray:create()
            arr:addObject(CCTintTo:create(0.1, targetTint, targetTint, targetTint))
            arr:addObject(CCTintTo:create(0.1, startTint, startTint, startTint))
            arr:addObject(CCCallFunc:create(function (...)

                if onSelectedCallback and type(onSelectedCallback) == "function" then
                    onSelectedCallback(idx + 1)
                end

                dropdownLayer:removeFromParentAndCleanup(true)
                dropdownLayer = nil

            end))
            menuItem:runAction(CCSequence:create(arr))

        end, priority = priority - 1, opacity = startTint})

        local color = G_ColorBlack
        if optionColor and optionColor[idx + 1] then
            color = optionColor[idx + 1]
        end
        G_addWrapLb(cell, ccp(20, size.height * 0.5), optionList[idx + 1], G_getLS(24, 16), size.width - 40, {anchorCcp = Anchor.MiddleLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter, fColor = color})

    end)
    dropdownListTv:setPosition(ccp(0, 3))
    dropdownListTv:setTableViewTouchPriority(priority - 2)
    dropdownListTv:setMaxDisToBottomOrTop(80)
    dropdownListTv:recoverToRecordPoint(ccp(0, 0))
    kuangSp:addChild(dropdownListTv)

    dropdownLayer:setAnchorPoint(ccp(0, 0))
    dropdownLayer:setPosition(ccp(0, 0))
    dropdownLayer:setBSwallowsTouches(true)
    dropdownLayer:setTouchPriority(priority)

    G_addScale9Sp2(dropdownLayer, Screen.center, "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter,noWait=true, clickWait=true, callFun = function (...)

        if onSelectedCallback and type(onSelectedCallback) == "function" then
            onSelectedCallback()
        end

        dropdownLayer:removeFromParentAndCleanup(true)
        dropdownLayer = nil

    end, opacity = 0, priority = priority})

    sceneGame:addChild(dropdownLayer, layerNum)
end

function acLhljBoxAuto:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




