
acCzsxyDialog=smallDialog:new()

function acCzsxyDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    G_ap("public/acCzsxy")

    return nc
end 

function acCzsxyDialog:init(layerNum, dialogSize)
    self.layerNum = layerNum

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(1, 1, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=dialogSize
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setOpacity(0)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    
    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    local function touch()
        self:close()
    end
    self.forbidLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    self.forbidLayer:setContentSize(G_VisibleSize)
    self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(self.forbidLayer)

    local bgPos = getCenterPoint(self.bgLayer)
    local topMaskSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(2, 2, 1, 1),touch)
    topMaskSp:setTouchPriority(-(self.layerNum-1)*20-2)
    topMaskSp:setAnchorPoint(ccp(0, 0))
    topMaskSp:setOpacity(0)
    topMaskSp:setContentSize(CCSizeMake(G_SW, 220))
    topMaskSp:setPosition(-G_SW*0.5, bgPos.y-220)
    self.dialogLayer:addChild(topMaskSp);

    local bottomMaskSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(2, 2, 1, 1),touch)
    bottomMaskSp:setTouchPriority(-(self.layerNum-1)*20-2)
    bottomMaskSp:setAnchorPoint(ccp(0, 1))
    bottomMaskSp:setOpacity(0)
    bottomMaskSp:setContentSize(CCSizeMake(G_SW, 200))
    bottomMaskSp:setPosition(-G_SW*0.5, -bgPos.y+200)
    self.dialogLayer:addChild(bottomMaskSp);

    local leftMaskSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(2, 2, 1, 1),touch)
    leftMaskSp:setTouchPriority(-(self.layerNum-1)*20-2)
    leftMaskSp:setAnchorPoint(ccp(0, 0))
    leftMaskSp:setOpacity(0)
    leftMaskSp:setContentSize(CCSizeMake(80, G_SH))
    leftMaskSp:setPosition(-G_SW*0.5, -bgPos.y)
    self.dialogLayer:addChild(leftMaskSp);

    local rightMaskSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(2, 2, 1, 1),touch)
    rightMaskSp:setTouchPriority(-(self.layerNum-1)*20-2)
    rightMaskSp:setAnchorPoint(ccp(1, 0))
    rightMaskSp:setOpacity(0)
    rightMaskSp:setContentSize(CCSizeMake(80, G_SH))
    rightMaskSp:setPosition(G_SW*0.5, -bgPos.y)
    self.dialogLayer:addChild(rightMaskSp);

    self:show()

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))

    self:refreshUI()
end

function acCzsxyDialog:refreshUI()

    if self.UIBkg ~= nil then
        self.UIBkg:removeFromParentAndCleanup(true)
        self.UIBkg = nil
    end
    self.UIBkg = CCNode:create()
    self.UIBkg:setContentSize(CCSizeMake(G_SW, G_SH))
    self.UIBkg:setAnchorPoint(ccp(0.5, 0.5))
    self.UIBkg:setPosition(G_SW*0.5, G_SH*0.5)
    self.bgLayer:addChild(self.UIBkg)

    local vo=acCzsxyVoApi:getAcVo()
    local cfg=acCzsxyVoApi:getCfg()

    local bkg = G_addSp(self.UIBkg, ccp(G_SW*0.5, G_SH*0.5+80), "ac_czsxy_bkg.png", {anchorCcp=ccp(0.5,0.5)})

    local bkgH = G_getH(bkg)
    local sx = 200
    local sy = bkgH-135

    -- title
    local titleVer = acCzsxyVoApi:getTitleVer()
    G_addLb(bkg, ccp(sx+3, sy-2-G_getLS(0,10)), getlocal("activity_czsxy_title_v"..titleVer), G_getLS(36,28), {anchorCcp=ccp(0.5,0.5),fColor=ccc3(104,73,56)})
    G_addLb(bkg, ccp(sx, sy-G_getLS(0,10)), getlocal("activity_czsxy_title_v"..titleVer), G_getLS(36,28), {anchorCcp=ccp(0.5,0.5)})

    -- info
    G_addInfoBtn(bkg, self.layerNum, ccp(G_SW-90, sy-65), 2, "ac_czsxy_info", {childNum=2, anchorCcp=ccp(0.5,0.5)})

    -- time
    sy = sy -55
    G_addLb(bkg, ccp(sx, sy), getlocal("activity_timeLabel"), 20, {anchorCcp=ccp(0.5,0.5)})
    sy = sy -30
    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
    G_addLb(bkg, ccp(sx, sy), timeStr, 20, {anchorCcp=ccp(0.5,0.5)})

    -- desc
    sy = sy - 35
    G_addLb(bkg, ccp(sx, sy), getlocal("activity_czsxy_desc"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5), fColor=ccc3(243,209,92)})


    local function buyFun(tag)
        local rdCfg = cfg.giftlist[tonumber(tag)]
        local payCfg=rdCfg==nil and (G_isGermony() and cfg.vipd or cfg.vipn) or (G_isGermony() and {rdCfg.rechargeGER, rdCfg.vipPointGem} or {rdCfg.rechargeCN, rdCfg.vipPointCN})
        local six = tonumber(payCfg[1])
        local parStr=(zgmatchCfg.czsxy+six-1).."_"..tag
        G_gotoPay(six,parStr,self.layerNum)
        G_closeAllCommonDialog()
        G_closeAllSmallDialog()
    end

    local function drawFun(tag)
        local function ttcallFun(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                if sData.data.czsxy then
                    acCzsxyVoApi:updateData(sData.data.czsxy)
                end
                if sData.data.reward then
                    FormatItem2(sData.data.reward,true,true,nil,self.bgLayer)
                end
                self:updateUI()

                G_dadian2("ac_czsxy_buy_"..tag, 1)
                local cacheStr = "czsxy2_"..playerVoApi:getUid()..vo.st
                if G_getCache(cacheStr)==nil or G_getCache(cacheStr)=="" then
                    G_setCache(cacheStr, "true")
                    G_dadian2("ac_czsxy_people", 1)
                end
            end
        end
        socketHelper:czsxy_receive(ttcallFun)
    end

    local function addBtn(cx, cy, payCfg, idx)
        if vo.zgFlag and vo.zgFlag~=tonumber(idx) then
            return
        end
        local btnStr1 = "newUI_btn2.png"
        local btnStr2 = "newUI_btn3.png"
        local btnStr3 = "newUI_btn2.png"
        local btnScale = 0.8
        local fColor = ccc3(38, 42, 60)
        local btn

        if idx==4 then
            btnScale = 1
            fColor = nil
            btnStr1 = "ac_czsxy_btn.png"
            btnStr2 = "ac_czsxy_btn.png"
            btnStr3 = "ac_czsxy_btn.png"
        end

        if vo.rFlag==true then
            -- 领取过
            btn = G_addBtn(bkg, self.layerNum, ccp(cx, cy), getlocal("activity_hadReward"), btnStr1, btnStr1, function()end, {anchorCcp=ccp(0.5,0), scale=btnScale, lbTag=111})
            btn:setEnabled(false)
        elseif vo.zgFlag then
            -- 购买了，可以领取奖励
            btn = G_addBtn(bkg, self.layerNum, ccp(cx, cy), getlocal("daily_scene_get"), btnStr2, btnStr2, drawFun, {tag=idx, anchorCcp=ccp(0.5,0),touchNum=3, scale=btnScale, lbTag=111})

            if idx==4 then
                local btnLb = tolua.cast(btn:getChildByTag(111),"CCLabelTTF")
                btnLb:setString("")
                G_addWrapLb(btn, G_getC(btn), getlocal("activity_czsxy_btn_draw_all"), 18, G_getW(btn)-10, {anchorCcp = ccp(0.5, 0.5),fColor = ccc3(98,48,23), lbType="center"})
            end
        else
            -- 未购买
            local payStr=G_getMoneyName2(payCfg[1])
            btn = G_addBtn(bkg, self.layerNum, ccp(cx, cy), payStr, btnStr3, btnStr3, buyFun, {anchorCcp=ccp(0.5,0),touchNum=3, tag=idx, scale=btnScale, lbTag=111})

            if idx==4 then
                local btnLb = tolua.cast(btn:getChildByTag(111),"CCLabelTTF")
                btnLb:setString("")
                G_addWrapLb(btn, G_getC(btn), getlocal("activity_czsxy_btn_buy_all")..payStr, 18, G_getW(btn)-10, {anchorCcp = ccp(0.5, 0.5),fColor = ccc3(98,48,23), lbType="center"})
            end
        end

        cy = cy - (idx==4 and 5 or 15)
        local vipPic = G_addSp(bkg, ccp(cx-30, cy), "vipPoint.png",{anchorCcp=ccp(0.5, 0.5), scale=0.4})
        G_addLb(vipPic, ccp(G_getW(vipPic)+5 , G_getH(vipPic)*0.5), payCfg[2], 22, {scale=2, anchorCcp = ccp(0, 0.5),fColor = fColor})
        return btn
    end

    local iw = 95
    local function addItem(cx, cy, by, rdCfg)
        local rdTb = FormatItem(rdCfg.r, true, true)
        local poolRd1 = FormatItem(cfg[rdCfg.pool[1]])
        local minNum=9999999
        local maxNum=0
        for k,v in pairs(poolRd1) do
            minNum = math.min(v.num, minNum)
            maxNum = math.max(v.num, maxNum)
        end
        poolRd1[1].minNum = minNum
        poolRd1[1].maxNum = maxNum
        table.insert(rdTb, poolRd1[1])
        if rdCfg.pool[2] then
            local minNum=9999999
            local maxNum=0
            local poolRd2 = FormatItem(cfg[rdCfg.pool[2]])
            for k,v in pairs(poolRd2) do
                minNum = math.min(v.num, minNum)
                maxNum = math.max(v.num, maxNum)
            end
            poolRd2[1].minNum = minNum
            poolRd2[1].maxNum = maxNum
            table.insert(rdTb, poolRd2[1])
        end
        for k, v in pairs(rdTb) do
            cy = cy - iw - (rdCfg.range==2 and 6 or 15)
            local isShow = not(v.minNum and v.maxNum)
            G_addItem(bkg, self.layerNum, ccp(cx, cy), iw, v, {anchorCcp=ccp(0.5,0.5),touchNum=4,isShowNum=isShow, isHideInfoPanelNum=not isShow})
            if v.minNum and v.maxNum then
                local numScaleY = 20/40
                local numBkg=G_addScale9Sp(bkg, ccp(cx, cy-iw*0.5), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iw, 40), {anchorCcp=ccp(0.5,0), childNum=3} )
                numBkg:setScaleY(numScaleY)
                local numLb = G_addLb(numBkg, G_getC(numBkg), getlocal("activity_czsxy_item_num", {v.minNum, v.maxNum}), 18, {anchorCcp=ccp(0.5,0.5)})
                numLb:setScaleY(1/numScaleY)
            end
        end

        local state = 0
        local payCfg=G_isGermony() and {rdCfg.rechargeGER, rdCfg.vipPointGem} or {rdCfg.rechargeCN, rdCfg.vipPointCN}
        addBtn(cx, by, payCfg, rdCfg.range)
    end
    addItem(140, bkgH-350+30, bkgH-796+30, cfg.giftlist[1])
    addItem(320, bkgH-298+30, bkgH-796+30, cfg.giftlist[2])
    addItem(490, bkgH-235+30, bkgH-796+30, cfg.giftlist[3])

    local state = 0
    local payCfg=G_isGermony() and cfg.vipd or cfg.vipn
    local btn = addBtn(G_SW*0.5, bkgH-950+30, payCfg, 4)

end

function acCzsxyDialog:updateUI()
    local vo = acCzsxyVoApi:getAcVo()
    if vo ~= nil and self.bgLayer then
        self:refreshUI()
    end
end

function acCzsxyDialog:dispose()
    G_rp("public/acCzsxy")

    self=nil
end
