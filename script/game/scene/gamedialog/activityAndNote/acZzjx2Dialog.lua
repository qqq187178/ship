-- 至臻精选2（春节版）
acZzjx2Dialog=commonDialog:new()

function acZzjx2Dialog:new(refreshCallFunc)
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.sid = 1--第几页
    self.sidTb = {{{}, {}},{{}, {}},{{}, {}},{{}, {}},{{}, {}},{{}, {}},{{}, {}}}--选择的物品集合
    self.redPointTb = {}
    self.refreshCallFunc=refreshCallFunc

    G_ap("public/acZzjx/acZzjx")
    G_ap("public/acWyjz/acWyjz")
    G_ap("public/acZzjx2V2/acZzjx2V2")
    G_ap("public/acZzjx2V2/acZzjx2V9_1")
    G_ap("public/acZzjx2V2/acZzjxV18")
    G_ap("public/newYearImages_2021/newYearImages_2021", 1)

    spriteController:addPlist("public/acWyjz/acWyjz2.plist")
    spriteController:addTexture("public/acWyjz/acWyjz2.pvr.ccz")

    return nc
end 

function acZzjx2Dialog:dispose()
    G_rp("public/acZzjx/acZzjx")
    G_rp("public/acWyjz/acWyjz")
    G_rp("public/acZzjx2V2/acZzjx2V2")
    G_rp("public/acZzjx2V2/acZzjx2V9_1")
    G_rp("public/acZzjx2V2/acZzjxV18")
    G_rp("public/newYearImages_2021/newYearImages_2021", 1)
    G_rj("public/acZzjx2V2/ac_zzjx2_v18_banner.jpg")

    spriteController:removePlist("public/acWyjz/acWyjz2.plist")
    spriteController:removeTexture("public/acWyjz/acWyjz2.pvr.ccz")

    self.layerNum = nil
    self.useDiscount={nil,nil,nil,nil,nil,nil}
    self.sid = nil
    self.sidTb = nil
    self.redPointTb = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    if self.refreshCallFunc then
        self.refreshCallFunc()
    end
    self = nil
end


function acZzjx2Dialog:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.zzjx2 then
            acZzjx2VoApi:updateData(sData.data.zzjx2)
            
            self:initTitle()
            -- self:updateUI()
        end
    end
    socketHelper:zzjx2_refresh(realSwitchSubTab)
end

function acZzjx2Dialog:initTitle()
    local vo=acZzjx2VoApi:getAcVo()
    self.useDiscount={false,false,false,false,false,false}

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    -- if self.closeBtnItem and (vo and vo.acCfg and vo.acCfg.version ~= 4 and vo.acCfg.version ~= 5 and vo.acCfg.version ~= 6 and vo.acCfg.version ~= 7) then
    --     self.closeBtnItem:setVisible(false)
    --     self.closeBtnItem:setEnabled(false)
    -- end
    -- 标题背景
    local function nilFunc()
    end
    local titleBg
    if vo and vo.acCfg and vo.acCfg.version == 1 then
        titleBg = G_addSp_noPlist(self.bgLayer, "public/newYearImages_2021/ac_newYear2021_titleBg.png", ccp(G_VisibleSizeWidth*0.5,G_SH), {anchorCcp=ccp(0.5,1), childNum=1})
    elseif vo and vo.acCfg and vo.acCfg.version == 2 then
        titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_zzjx2_v2_dtitleBg.png",CCRect(318, 78, 2, 1),function()end);--78
        titleBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,610))
        titleBg:setAnchorPoint(ccp(0.5,1))
        titleBg:setPosition(G_SW/2,G_SH)
        self.bgLayer:addChild(titleBg)
    elseif vo and vo.acCfg and (vo.acCfg.version == 3) then
        titleBg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-5), "ac_wyjz_TitleBg.png", {anchorCcp=ccp(0.5,1),childNum=1})
    end
    --local titleBg = G_addSp_noPlist(self.bgLayer, "public/newYearImages_2021/ac_newYear2021_titleBg.png", ccp(G_VisibleSizeWidth*0.5,G_SH), {anchorCcp=ccp(0.5,1), childNum=1})

    -- 关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        if self.closeCallFunc then
            self.closeCallFunc()
        end
        self:close()
    end
    if vo and vo.acCfg and (vo.acCfg.version == 1 or vo.acCfg.version == 2) then
        local closeBtnItem = GetButtonItem("ac_zzjx2_v2_closeBtn.png", "ac_zzjx2_v2_closeBtn_down.png", "ac_zzjx2_v2_closeBtn_down.png", close, nil, nil, nil);
        closeBtnItem:setPosition(0, 0)
        closeBtnItem:setAnchorPoint(CCPointMake(1,1))
        self.closeBtn = CCMenu:createWithItem(closeBtnItem)
        self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        self.closeBtn:setPosition(ccp(G_getW(titleBg) - 25, G_getH(titleBg)-15))
        titleBg:addChild(self.closeBtn, 3)
    elseif vo and vo.acCfg and vo.acCfg.version == 3 then
        local closeBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
        closeBkg:setContentSize(CCSizeMake(50, 50))
        closeBkg:setAnchorPoint(CCPointMake(1,1))
        closeBkg:setPosition(ccp(G_getW(titleBg) - 5, G_getH(titleBg)-10))
        closeBkg:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        titleBg:addChild(closeBkg, 3)
        closeBkg:setOpacity(0)
        local closeBtnItem = GetButtonItem("ac_wyjz_closeBtn2.png", "ac_wyjz_closeBtn1.png", "ac_wyjz_closeBtn1.png", close, nil, nil, nil);
        closeBtnItem:setPosition(0, 0)
        closeBtnItem:setAnchorPoint(CCPointMake(1,1))
        self.closeBtn = CCMenu:createWithItem(closeBtnItem)
        self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        self.closeBtn:setPosition(ccp(G_getW(titleBg) - 5, G_getH(titleBg)-10))
        titleBg:addChild(self.closeBtn, 3)
    end
    

    -- 标题颜色
    --self.titleLabel:setColor(ccc3(255, 231, 183))

    -- 底图
    --G_addScale9Sp(self.bgLayer, ccp(G_SW / 2, 0), "ac_newYear2021_contentBg.png", CCRect(320,295,1,1), CCSizeMake(G_SW , G_SH - G_getH(titleBg)), {anchorCcp=ccp(0.5, 0), childNum=1})

    local vo=acZzjx2VoApi:getAcVo()
    local cfg=vo.acCfg

    local sy=G_VisibleSizeHeight-80
    local fontSize = G_getLS(20, 18)
    -- 活动时间
	--local timebg=G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth / 2, sy - 55), "ac_jntt_timeBg.png", CCRect(290,16,1,1), CCSizeMake(G_VisibleSizeWidth - 60 , 33), {anchorCcp=ccp(0.5,1), childNum=3} )
    local timebg=G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth / 2, sy - 50), "ac_zzjx2_v2_grayBg.png", CCRect(1,1,1,1), CCSizeMake(G_VisibleSizeWidth , 55), {anchorCcp=ccp(0.5,1),childNum=3} )
    if vo and vo.acCfg and vo.acCfg.version == 1 then
        G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, G_getH(timebg) / 2), getlocal("activity_timeLabel").." : "..acZzjx2VoApi:getTimeStr(), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    elseif vo and vo.acCfg and (vo.acCfg.version == 2 or vo.acCfg.version == 3 or vo.acCfg.version >= 4) then
        local timeLb,timeLb2 = G_addAcTime(timebg, vo.st, vo.acEt, ccp(G_SW/2, timebg:getContentSize().height -5), {anchorCcp=ccp(0.5,1), type=1, fsize=22, fColor=G_attributeColor})
        timeLb:setColor(G_attributeColor)
        timeLb2:setColor(G_attributeColor)
    end

    -- i
    local infoStr = "ac_zzjx2_info"
    local infonum = 5
    local strKeyTb
    if vo and vo.acCfg and vo.acCfg.version == 3 then -- 圣诞节
        infoStr = "ac_zzjx2_v10_info"
        infonum = 7
        if G_isGermony() == true then
            infonum = 5
        end
    elseif vo and vo.acCfg and vo.acCfg.version == 4 then
        infoStr = "ac_zzjx2_v4_info"
        infonum = 7
        if vo.version == 6 then
            infonum = 5
        end
    elseif vo and vo.acCfg and vo.acCfg.version == 6 then
        infoStr = "ac_zzjx2_v6_info"
        infonum = 7
        if vo.version == 9 then
            infonum = 5
        end
    elseif vo and vo.acCfg and vo.acCfg.version == 7 then
        infoStr = "ac_zzjx2_v7_info"
        infonum = 5
    elseif vo and vo.acCfg and vo.acCfg.version == 8 then
        infoStr = "ac_zzjx2_v8_info"
        infonum = 7
        if vo.version == 12 then
            infonum = 5
        end
    elseif vo and vo.acCfg and vo.acCfg.version == 9 then
        infoStr = "ac_zzjx2_v9_info"
        infonum = 7
        if vo.version == 12 then
            infonum = 5
        end
    elseif vo and vo.acCfg and vo.acCfg.version == 10 then
        infoStr = "ac_zzjx2_v10_info"
        infonum = 7
    elseif vo and vo.acCfg and vo.acCfg.version == 11 then
        infoStr = "ac_zzjx2_v11_info"
        infonum = 7
        if vo.version == 19 then
            infonum = 5
        end
    elseif vo and vo.acCfg and vo.acCfg.version == 12 then
        infoStr = "ac_zzjx2_v12_info"
        infonum = 7
        if vo.version == 21 then
            infonum = 5
        end
    elseif vo and vo.acCfg and vo.acCfg.version == 13 then
        infoStr = "ac_zzjx2_v13_info"
        infonum = 7
        if vo.version == 23 then
            infonum = 5
        end
    elseif vo and vo.acCfg and vo.acCfg.version == 14 then
        infoStr = "ac_zzjx2_v14_info"
        infonum = 7
        if vo.version == 23 then
            infonum = 5
        end
    elseif vo and vo.acCfg and vo.acCfg.version == 15 then
        infoStr = "ac_zzjx2_v15_info"
        infonum = 7
        if vo.version == 23 then
            infonum = 5
        end
    elseif vo and vo.acCfg and vo.acCfg.version == 16 then
        infoStr = "ac_zzjx2_v16_info"
        infonum = 5
        if vo.version == 23 then
            infonum = 5
        end
    elseif vo and vo.acCfg and vo.acCfg.version == 17 then
        infoStr = "ac_zzjx2_v17_info"
        infonum = 7
        if vo.version == 23 then
            infonum = 5
        end
        if G_isGermony() == true then
            infonum = 6
        end
    elseif vo and vo.acCfg and vo.acCfg.version >= 18 then
        infoStr = "ac_zzjx2_v18_info"
        infonum = 7
        if vo.version == 31 or vo.version == 33 then
            infonum = 5
        end
        if G_isGermony() then
            infonum = 5
        end
        local otherReward = vo.acCfg.chargeList[#vo.acCfg.chargeList][1].reward
        local rInfo = FormatItem(otherReward, nil, true)
        local info5Str = getlocal("ac_zzjx2_v"..vo.acCfg.version.."_info5", {rInfo[1].name})
        if rInfo[2] then
            info5Str = getlocal("ac_zzjx2_v"..vo.acCfg.version.."_info5_2", {rInfo[1].name, rInfo[2].name})
        end
        strKeyTb = {nil, nil, nil, nil, info5Str}
    end
    G_addInfoBtn(timebg, self.layerNum, ccp(G_getW(timebg)+5, G_getH(timebg)/2), infonum, infoStr, {childNum=5, anchorCcp=ccp(1, 0.5), paramTb={}, strKeyTb=strKeyTb})

    -- 最底下的背景
    local bkg1Pic = "public/acZzjx2V2/ac_zzjx2_v2_banner.jpg"
    if vo and vo.acCfg and vo.acCfg.version == 4 then
        bkg1Pic = "public/acZzjx2V2/ac_zzjx2_v4_banner.jpg"
    elseif vo and vo.acCfg and (vo.acCfg.version == 3 or vo.acCfg.version == 5) then
        bkg1Pic = "public/acWyjz/ac_frnd21_zzjx2_Banner.jpg"
    elseif vo and vo.acCfg and vo.acCfg.version == 6 then
        bkg1Pic = "public/acZzjx2V2/ac_zzjx2_v6_banner.jpg"
    elseif vo and vo.acCfg and vo.acCfg.version == 7 then
        bkg1Pic = "public/acZzjx2V2/ac_zzjx2_v7_banner.jpg"
    elseif vo and vo.acCfg and vo.acCfg.version == 8 then
        bkg1Pic = "public/acZzjx2V2/ac_zzjx2_v8_banner.jpg"
    elseif vo and vo.acCfg and vo.acCfg.version == 9 then
        bkg1Pic = "public/acZzjx2V2/ac_zzjx2_v9_banner.jpg"
    elseif vo and vo.acCfg and vo.acCfg.version == 10 then
        bkg1Pic = "public/acZzjx2V2/ac_zzjx2_v10_banner.jpg"
    elseif vo and vo.acCfg and vo.acCfg.version == 11 then
        bkg1Pic = "public/acZzjx2V2/ac_zzjx2_v11_banner.jpg"
    elseif vo and vo.acCfg and vo.acCfg.version == 12 then
        bkg1Pic = "public/acZzjx2V2/ac_zzjx2_v12_banner.jpg"
    elseif vo and vo.acCfg and vo.acCfg.version == 13 then
        bkg1Pic = "public/acZzjx2V2/ac_zzjx2_v13_banner.jpg"
    elseif vo and vo.acCfg and vo.acCfg.version == 14 then
        bkg1Pic = "public/acZzjx2V2/ac_zzjx2_v14_banner.jpg"
    elseif vo and vo.acCfg and vo.acCfg.version == 15 then
        bkg1Pic = "public/acZzjx2V2/ac_zzjx2_v15_banner.jpg"
    elseif vo and vo.acCfg and vo.acCfg.version == 16 then
        bkg1Pic = "public/acZzjx2V2/ac_zzjx2_v16_banner.jpg"
    elseif vo and vo.acCfg and vo.acCfg.version == 17 then
        bkg1Pic = "public/acZzjx2V2/ac_zzjx2_v17_banner.jpg"
    elseif vo and vo.acCfg and (vo.acCfg.version == 18 or vo.acCfg.version == 20) then
        bkg1Pic = "public/acZzjx2V2/ac_zzjx2_v"..vo.acCfg.version.."_banner.jpg"
    elseif vo and vo.acCfg and vo.acCfg.version == 19 then
        bkg1Pic = "public/acGroupImages/acGroup_ZHP1_mainBG.jpg"
    elseif vo and vo.acCfg and vo.acCfg.version == 21 then
        bkg1Pic = "public/acZzjx2V2/ac_zzjx2_v21_banner.jpg"
    elseif vo and vo.acCfg and vo.acCfg.version == 22 then
        bkg1Pic = "public/acZzjx2V2/ac_zzjx2_v22_banner.jpg"
    elseif vo and vo.acCfg and vo.acCfg.version == 23 then
        bkg1Pic = "public/acZzjx2V2/ac_zzjx2_v23_banner.jpg"
    elseif vo and vo.acCfg and vo.acCfg.version == 24 then
        bkg1Pic = "public/acZzjx2V2/ac_zzjx2_v24_banner.jpg"
    end
    local bkg1=G_addSp_noPlist(self.bgLayer, bkg1Pic, ccp(G_SW*0.5, sy - 50), {anchorCcp=ccp(0.5,1), childNum=2})
    
    if vo and vo.acCfg and vo.acCfg.version == 14 then--底下冒火星
        local BottomBkg = G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0)})
    end

    -- 主体内容
    local cellH = G_SH - 80
    if vo and (vo.version == 67 or vo.version == 68) then
        cellH = G_SH - 70
    end
    local len = 1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0, 0), nil, CCSizeMake(G_VisibleSizeWidth, cellH), callFun, callFun2, cellH, len, {childNum=3})

    -- 一行说明
    G_addWrapLb(self.bgLayer, ccp(G_SW*0.5, 15), getlocal("ac_zzjx_lb3"), G_getLS(20,16), 600,{anchorCcp=ccp(0.5, 0), lbType="center", fColor=ccc3(227, 139, 105),childNum=9})

end

function acZzjx2Dialog:tvHandler(cell,idx,cellH)
    local vo=acZzjx2VoApi:getAcVo()
    local cfg=vo.acCfg
    local function btnHandler(a,b,tag)
        self.sid=tag
        self:updateUI()
    end
    local fontSize = G_getLS(20, 16)

    for k,v in pairs(cfg.chargeList) do -- tabBtn 
        local btnColor=ccc3(165, 127, 88)
        if vo and vo.acCfg and (vo.acCfg.version == 6 or vo.acCfg.version == 7)  then
            btnColor = ccc3(93,107,113)
        end
        local btnH=46
        local btnPic="ac_zzjx2_tabBtn.png"
        if self.sid==k then
            btnColor=ccc3(255, 243, 205)
            btnPic="ac_zzjx2_tabBtn_down.png"
        end
        local btnW=630/(#cfg.chargeList) - 2
        local sx=5
        local btn=G_addScale9Sp(cell, ccp(sx+(k-1)*(btnW+2),cellH - 5), btnPic, CCRect(48,1,1,1), CCSizeMake(btnW,btnH), {tag=k,anchorCcp=ccp(0,1), layerNum=self.layerNum, callFun=btnHandler, childNum=5})

        local btnPrice = acZzjx2VoApi:getBtnPrice(v[1].price)
        G_addLb(btn, ccp(btn:getContentSize().width*0.5, btn:getContentSize().height*0.5), btnPrice, fontSize, {anchorCcp=ccp(0.5,0.5), fColor=btnColor})
        
        -- 红点
        local redPointIcon = G_addSp(btn, ccp(G_getW(btn) - 8, G_getH(btn)+5), "NumBg.png", {anchorCcp=ccp(0.5, 1), childNum = 1})
        redPointIcon:setScale(0.8)
        redPointIcon:setVisible(acZzjx2VoApi:checkCanGetAward(k))
        self.redPointTb[k] = redPointIcon
    end

    local singleContentHeight = 300
    local centerX = G_SW * 0.5
    -- 可以拉伸的那个底板
    local backSpriePic = "ac_zzjx2_v2_contentBg.png"
    local backSprieParam = CCRect(10, 200, 1, 1)
    local bgingYParam = 0
    local IconSize = 80
    if vo and vo.acCfg and vo.acCfg.version == 3 then
        backSpriePic = "ac_zzjx2_v3_contentBg.png"
        backSprieParam = CCRect(10, 2, 1, 1)
        bgingYParam = 130
        IconSize = 100
    end
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName(backSpriePic, backSprieParam, function () end)
    backSprie:setContentSize(CCSizeMake(645, G_SH-475))
    if vo and vo.acCfg and vo.acCfg.version == 3 then
        backSprie:setContentSize(CCSizeMake(645, 450))
    end
    backSprie:setPosition(ccp(centerX, 0))
    backSprie:setAnchorPoint(ccp(0.5, 0))
    cell:addChild(backSprie, 1)
    if vo and vo.acCfg and vo.acCfg.version >= 4 then
        backSprie:setOpacity(0)
    end

    -- 礼包内容
    local beginY = G_getH(backSprie)- 120 -- 起始位置
    if vo and vo.acCfg and vo.acCfg.version == 3 then
        beginY = G_getH(backSprie) + bgingYParam
    end
    for i = 1, #cfg.chargeList[self.sid] do
        local singleCfg = cfg.chargeList[self.sid][i]
        local function addFunc(a,b,tag)
            -- 选择奖励的弹板
            self:showRewardSelectDialog(self.sid, i, tag)
        end

        local contentY = beginY - (i - 1) * singleContentHeight
        -- 标题
        local addY = (vo and vo.acCfg and vo.acCfg.version == 3) and G_is5x(0,-80) or G_is5x(0,130)
        local titleBkg = G_addSp(cell, ccp(centerX, contentY+addY), "ac_zzjx2_v2_titleBg.png", {anchorCcp=ccp(0.5, 1), childNum = 4})
        if vo and vo.acCfg and (vo.acCfg.version == 3 or vo.acCfg.version >= 4) then
            titleBkg:setOpacity(0)
        end
        local lbPosY = 0
        local itemName = getlocal("ac_zzjx_giftName_"..self.sid.."_"..i)
        if vo and vo.acCfg and (vo.acCfg.version == 3 or vo.acCfg.version >= 4) then
            lbPosY = 52
            itemName = getlocal("ac_zzjx2_giftName_"..self.sid.."_"..i.."_v"..vo.acCfg.version)
        end
        if vo and vo.acCfg and vo.acCfg.version >= 18 then
            itemName = getlocal("ac_zzjx2_giftName_"..self.sid.."_"..i.."_v16")
        end
        G_addLb(titleBkg, ccp(titleBkg:getContentSize().width * 0.5, titleBkg:getContentSize().height * 0.5 - lbPosY), itemName, fontSize, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255, 243, 205)})
        -- 内容
        local contentBkgPic = "ac_zzjx2_v2_itemBg.png"
        local itemAddBgPic = "ac_zzjx2_v2_iconAdd.png"
        if vo and vo.acCfg and vo.acCfg.version == 3 then
            contentBkgPic = "ac_zzjx2_v3_itemBg.png"
            itemAddBgPic = "ac_zzjx2_v3_iconAdd.png"
        elseif vo and vo.acCfg and vo.acCfg.version == 4 then
            contentBkgPic = "ac_zzjx2_v4_dtitleBg.png"
            itemAddBgPic = "ac_zzjx2_v4_iconAdd.png"
        elseif vo and vo.acCfg and vo.acCfg.version == 6 then
            contentBkgPic = "ac_zzjx2_v6_dtitleBg.png"
            itemAddBgPic = "ac_zzjx2_v6_iconAdd.png"
        elseif vo and vo.acCfg and vo.acCfg.version == 7 then
            contentBkgPic = "ac_zzjx2_v6_dtitleBg.png"
            itemAddBgPic = "ac_zzjx2_v6_iconAdd.png"
        elseif vo and vo.acCfg and vo.acCfg.version == 8 then
            contentBkgPic = "ac_zzjx2_v8_dtitleBg.png"
            itemAddBgPic = "ac_zzjx2_v8_iconAdd.png"
        elseif vo and vo.acCfg and vo.acCfg.version == 9 then
            contentBkgPic = "ac_zzjx2_v9_dtitleBg.png"
            itemAddBgPic = "ac_zzjx2_v9_iconAdd.png"
        elseif vo and vo.acCfg and vo.acCfg.version == 10 then
            contentBkgPic = "ac_zzjx2_v10_dtitleBg.png"
            itemAddBgPic = "ac_zzjx2_v10_iconAdd.png"
        elseif vo and vo.acCfg and vo.acCfg.version == 11 then
            contentBkgPic = "ac_zzjx2_v11_dtitleBg.png"
            itemAddBgPic = "ac_zzjx2_v11_iconAdd.png"
        elseif vo and vo.acCfg and vo.acCfg.version == 12 then
            contentBkgPic = "ac_zzjx2_v12_dtitleBg.png"
            itemAddBgPic = "ac_zzjx2_v12_iconAdd.png"
        elseif vo and vo.acCfg and vo.acCfg.version == 13 then
            contentBkgPic = "ac_zzjx2_v13_dtitleBg.png"
            itemAddBgPic = "ac_zzjx2_v13_iconAdd.png"
        elseif vo and vo.acCfg and vo.acCfg.version == 14 then
            contentBkgPic = "ac_zzjx2_v14_dtitleBg.png"
            itemAddBgPic = "ac_zzjx2_v14_iconAdd.png"
        elseif vo and vo.acCfg and vo.acCfg.version == 15 then
            contentBkgPic = "ac_zzjx2_v15_dtitleBg.png"
            itemAddBgPic = "ac_zzjx2_v15_iconAdd.png"
        elseif vo and vo.acCfg and vo.acCfg.version == 16 then
            contentBkgPic = "ac_zzjx2_v16_dtitleBg.png"
            itemAddBgPic = "ac_zzjx2_v16_iconAdd.png"
        elseif vo and vo.acCfg and vo.acCfg.version >= 17 then
            contentBkgPic = "ac_zzjx2_v17_dtitleBg.png"
            itemAddBgPic = "ac_zzjx2_v17_iconAdd.png"
        else
            contentBkgPic = "ac_zzjx2_v18_dtitleBg.png"
            itemAddBgPic = "ac_zzjx2_v18_iconAdd.png"
        end
        local contentBkg = G_addSp(cell, ccp(centerX, titleBkg:getPositionY() - G_getH(titleBkg) - 10), contentBkgPic, {anchorCcp=ccp(0.5, 1), childNum = 2})
        
        local itemWidth = 115
        local midW1=20
        if vo and vo.acCfg and (vo.acCfg.version == 3 or vo.acCfg.version >= 4) then
            itemWidth = 130
        end
        local sx=G_getCenterSx(G_getW(contentBkg), itemWidth, singleCfg.choiceNum, midW1)
        for ii = 1, singleCfg.choiceNum do
            -- 带加号的道具图标底
            local itemAddBg = G_addSp(contentBkg, ccp(sx + (ii-1)*(itemWidth + midW1), G_getH(contentBkg) * 0.5), itemAddBgPic, {anchorCcp=ccp(0.5, 0.5), childNum = 1, layerNum=self.layerNum, touchNum=2, callFun=addFunc, tag=ii})
            if vo.charge then
                self.sidTb[self.sid][i][ii] = vo.charge[self.sid][i][4][ii]
            end
            if self.sidTb[self.sid][i][ii] ~= nil and self.sidTb[self.sid][i][ii] ~= 0 then
                local key = singleCfg.choiceR[ii]
                local reward = FormatItem(cfg.rewardList[key], true, true)[self.sidTb[self.sid][i][ii]]
                if reward then
                    -- 道具图标
                    local icon, iconScale = G_getItemIcon(reward, IconSize, true, self.layerNum)
                    icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                    icon:setAnchorPoint(ccp(0.5, 0.5))
                    icon:setPosition(ccp(G_getW(itemAddBg)/2, G_getH(itemAddBg)/2))
                    itemAddBg:addChild(icon, 1)

                    -- 数量标签
                    local numLabel = GetTTFLabel("x"..FormatNumber(reward.num), 20 / iconScale)
                    numLabel:setAnchorPoint(ccp(1, 0))
                    numLabel:setPosition(icon:getContentSize().width - 10, 5)
                    icon:addChild(numLabel, 1)

                    if reward.type == "p" then
                        G_showPropDetail2(reward.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
                    end

                    -- 更换按钮
                    G_addSp(itemAddBg, ccp(G_getW(itemAddBg) + 5, G_getH(itemAddBg) + 5), "ac_zzjx_btnRefresh.png", {anchorCcp=ccp(1, 1), childNum = 2, layerNum=self.layerNum, touchNum=3, callFun=addFunc, tag=ii})
                end
            end
        end

        -- 数量标签
        local curBuyNum = vo.charge[self.sid][i][1] -- 已经购买的次数
        local curGetNum = vo.charge[self.sid][i][2] -- 奖励已经领取的次数
        local buyLimit = singleCfg.limit-- 购买次数上限
        local numLbPosY=0
        if vo and vo.acCfg and vo.acCfg.version == 3 then
            numLbPosY = 30
        elseif vo and vo.acCfg and (vo.acCfg.version == 5 or vo.acCfg.version == 12) then
            numLbPosY = 15
        elseif vo and vo.acCfg and (vo.acCfg.version == 8 or vo.acCfg.version == 9 or vo.acCfg.version == 10 or vo.acCfg.version == 11 or vo.acCfg.version == 18) then
            numLbPosY = 10
        -- elseif vo and vo.acCfg and vo.version == 12
        end
        local numLb = G_addLb(cell, ccp(centerX, contentBkg:getPositionY() - G_getH(contentBkg) + 10 - numLbPosY), getlocal("ac_zzjx_lb1", {math.max(buyLimit - curBuyNum, 0), buyLimit}), fontSize, {anchorCcp=ccp(0.5, 1)})
        
        -- 按钮
        local six=self:getPayData() --返回配置文件中档位对应的price字段
        local moneyNum=G_getMoney_ac(six)
        local rMoneyNum=G_getMoney_ac(six)
        if self.useDiscount[self.sid] and self.useDiscount[self.sid] == true then
            local six=self:getPayData(true)
            local discountTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
            moneyNum=discountTb[six].rmb
        end
        local getGoldNum=G_getGold_ac(six)
        local canGetAward = (curBuyNum > 0 and curGetNum < curBuyNum) or (six == 0 and curGetNum < curBuyNum)
        local function clkHandler()
            local six=self:getPayData()
            if canGetAward then -- 买完了并且可领取奖励
                local function getFunc()
                    local function realSwitchSubTab(fn, data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true and sData.data.zzjx2 then
                            acZzjx2VoApi:updateData(sData.data.zzjx2)
                            -- 奖励提示
                            local reward=FormatItem(sData.data.zzjx2.reward)
                            for m,n in pairs(reward) do
                                if n.type == "aum" then
                                else
                                    G_addPlayerAward(n.type,n.key,n.id,n.num,nil,true)
                                end
                            end
                            G_showRewardTip(reward,true)

                            if sData.data.zzjx2.use and sData.data.zzjx2.use == 1 then
                                G_dadian2("ac_zzjx2_discount_"..self.sid,1)
                            end
                            self.sidTb[self.sid][i]={}
                            self:updateUI()
                        end
                    end
                    socketHelper:zzjx2_get(self.sid, i, realSwitchSubTab) -- 选择奖励tb  第几个档位  第几组奖励
                end
                
                local needChooseNum = cfg.chargeList[self.sid][i].choiceNum
                local hasLeft = false
                for j = 1, #self.sidTb[self.sid][i] do
                    if self.sidTb[self.sid][i][j] == 0 then
                        hasLeft = true
                    end
                end
                if hasLeft then -- 没选够数量
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zzjx_lb4",{needChooseNum}),30)
                else
                    if vo and vo.acCfg and vo.acCfg.version == 6 then
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getFunc,getlocal("dialog_title_prompt"),getlocal("ac_zzjx2_lb2_v6"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
                    elseif vo and vo.acCfg and vo.acCfg.version >= 7 and vo.acCfg.version < 18 then
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getFunc,getlocal("dialog_title_prompt"),getlocal("ac_zzjx2_lb2_v"..vo.acCfg.version),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
                    elseif vo and vo.acCfg and vo.acCfg.version >= 18 then
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getFunc,getlocal("dialog_title_prompt"),getlocal("ac_zzjx2_lb2_v18"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
                    else
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getFunc,getlocal("dialog_title_prompt"),getlocal("ac_zzjx2_lb2"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
                    end 
                end
            elseif curBuyNum < buyLimit then -- 买礼包
                local discountItem = FormatItem(vo.acCfg.chargeList[self.sid][1].discountProp)[1]
                if discountItem and self.useDiscount[self.sid] and self.useDiscount[self.sid] == true then
                    bagVoApi:useItemNumId(discountItem.id,1)
                end
                local parStr=(zgmatchCfg.zzjx2+six-1).."_"..self.sid.."_"..i
                if self.useDiscount[self.sid] and self.useDiscount[self.sid] == true then
                    parStr=(zgmatchCfg.zzjx2+six-1).."_"..self.sid.."_"..i.."_1"
                end
                if G_curPlatName()=="0" then
                    ------- 直购测试接口 --------
                    local function callBack()
                        self:close()
                        G_closeAllCommonDialog()
                    end
                    acZzjx2VoApi:zgTest(parStr, callBack)
                    ----- 直购测试接口 --------
                else
                    if self.useDiscount[self.sid] and self.useDiscount[self.sid] == true then
                        local six=self:getPayData(true)
                        vipVoApi:gotoRecharge_forZeroPay(six, parStr)
                    else
                        G_goZeroPay(six,parStr,self.layerNum)
                    end
                    
                    --需要先关掉本面板再执行关闭其他面板的操作
                    self:close()
                    G_closeAllCommonDialog()
                end
            end
        end
        local payCfg=G_getPayCfg("platCfgStoreCfg")
        local mType=payCfg.moneyType[GetMoneyName()]
        local btnStr=getlocal("ac_dybjj_lb1",{moneyNum,mType})
        if six == 0 then
            btnStr=getlocal("daily_lotto_tip_2")
        elseif canGetAward then -- 领取
            btnStr=getlocal("ac_anniversary2_btn_get")
        elseif curBuyNum >= buyLimit and curGetNum >= curBuyNum then -- 都领完了
            btnStr=getlocal("ac_anniversary2_btn_got")
        end
        local btn1, btn2  =  "BtnRecharge.png", "BtnRecharge_Down.png"
        local btnX = 25
        if vo and vo.acCfg and vo.acCfg.version == 9 then
            btn1, btn2  =  "ac_zzjx2_longbtn.png", "ac_zzjx2_longbtn.png"
        elseif vo and vo.acCfg and vo.acCfg.version == 10 then
            btn1, btn2  =  "ac_zzjx2_longbtn.png", "ac_zzjx2_longbtn.png" 
        elseif vo and vo.acCfg and (vo.acCfg.version == 11 or vo.acCfg.version == 12 or vo.acCfg.version == 18) then
            btn1, btn2  =  "ac_zzjx2_longbtn.png", "ac_zzjx2_longbtn.png" 
        elseif vo and vo.acCfg and vo.acCfg.version >= 19 then
            btnX = 55
            btn1, btn2  =  "newUI_btn8.png", "newUI_btn8.png" 
        end
        local btn,btnmenu=G_addBtn(cell, self.layerNum, ccp(centerX, numLb:getPositionY() - G_getH(numLb) - 10), "", btn1, btn1, clkHandler,{anchorCcp=ccp(0.5,1), lbTag=1000})
        btn:setEnabled((curBuyNum < buyLimit) or canGetAward)
        self.btnLb = G_addLb(btn, getCenterPoint(btn), btnStr, G_getLS(22, 22), {anchorCcp=ccp(0.5, 0.5)})
        -- tolua.cast(btn:getChildByTag(1000),"CCLabelTTF")

        --新增满减卡
        if vo and vo.acCfg and vo.acCfg.chargeList[self.sid][1].discountPrice ~= nil then
            local discountItem = FormatItem(vo.acCfg.chargeList[self.sid][1].discountProp)[1]
            if self.useDiscount[self.sid] and self.useDiscount[self.sid] == true then
                -- self.btnLb:setColor(G_orangeBtnColor)
                self.btnLb:setAnchorPoint(ccp(0.5,0.5))
                self.btnLb:setPositionX(G_getW(btn)/4*3)
                self.btnLb:setString(getlocal("ac_dybjj_lb1",{moneyNum,mType}))
                local rnumLb = G_addLb(btn, ccp(G_getW(btn)/4,G_getH(btn)/2), getlocal("ac_dybjj_lb1",{rMoneyNum,mType}), G_getLS(20, 20), {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(253, 249, 148)})
                G_addSp(rnumLb, ccp(G_getW(rnumLb)/2,G_getH(rnumLb)/2), "ac_zzjx2_v3_delete.png", {anchorCcp=ccp(0.5,0.5),scaleX=1.8})
            end
            local function clickCheckBox()
                if self.useDiscount[self.sid] and self.useDiscount[self.sid] == true then
                    self.useDiscount[self.sid] = false
                    self:updateUI()
                else
                    if canGetAward then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("guidMgrForTask_12",{discountItem.name}),30)
                    elseif curBuyNum >= buyLimit and curGetNum >= curBuyNum then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_shop_num_not_tip"),30)
                    elseif bagVoApi:getItemNumId(discountItem.id) < 1 then
                        local vo=acZzjx2VoApi:getAcVo()
                        if vo and vo.acCfg.version == 6 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zzjx2_disCountLb_ne_v6"),30)
                        elseif vo and vo.acCfg.version >= 7 and vo.acCfg.version < 18 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zzjx2_disCountLb_ne_v"..vo.acCfg.version),30)
                        elseif vo and vo.acCfg and vo.acCfg.version >= 18 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zzjx2_disCountLb_ne_v18"),30)
                        else
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zzjx2_disCountLb_ne_v3"),30)
                        end
                    else
                        self.useDiscount[self.sid] = true
                        self:updateUI()
                    end
                    
                end
            end
            local checkBkg = G_addSp(btn, ccp(0,0), "ac_wyhd_0.png", {anchorCcp=ccp(0,1),opacity=0,scale=1.4})
            if self.useDiscount[self.sid] and self.useDiscount[self.sid] == true then
                G_addSp(checkBkg, ccp(40,G_getH(checkBkg)/2), "ac_wyhd_3.png", {anchorCcp=ccp(0,0.5),layerNum=self.layerNum,callFun=clickCheckBox,touchNum=1})
            else
                G_addSp(checkBkg, ccp(40,G_getH(checkBkg)/2), "ac_wyhd_4.png", {anchorCcp=ccp(0,0.5),layerNum=self.layerNum,callFun=clickCheckBox,touchNum=1})
            end
            local checkLb = G_addLb(btn, ccp(btnX+30,-22), getlocal("ac_zzjx2_disCountLb_v3",{discountItem.name}), G_getLS(20,14), {anchorCcp=ccp(0,0.5),fColor=ccc3(253, 239, 148)})
            if vo and vo.acCfg.version == 6 then
                checkLb:setString(getlocal("ac_zzjx2_disCountLb_v6",{discountItem.name}))
            elseif vo and vo.acCfg.version == 7 then
                checkLb:setString(getlocal("ac_zzjx2_disCountLb_v7",{discountItem.name}))
            end
            checkBkg:setPosition(ccp(G_getW(btn)/2 - 185,0))
            local clickArea = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),clickCheckBox)
            clickArea:setTouchPriority(-(self.layerNum-1)*20-3)
            clickArea:setContentSize(CCSizeMake(270/1.4,30))
            clickArea:setVisible(false)
            clickArea:setAnchorPoint(ccp(0,0))
            clickArea:setPosition(20,-2)--150
            checkBkg:addChild(clickArea,6)
        end
    
        -- 可获得的钻石数量
        if tonumber(getGoldNum)>0 then
            local gemLb=G_addLb(cell, ccp(50, numLb:getPositionY() - G_getH(numLb) - 40 ), getlocal("ac_zglb_lb9",{getGoldNum}), G_getLS(22,18), {anchorCcp=ccp(0,0.5)})
            local addSpCcp=ccp(gemLb:getPositionX()+gemLb:getContentSize().width, gemLb:getPositionY())
            G_addSp(cell, addSpCcp, "IconGold.png", {anchorCcp=ccp(0,0.5), scale=1})
        end

        -- 可以获得的道具数量
        if singleCfg.reward then
            local cfgReward = FormatItem(singleCfg.reward)
            local getItemOther = cfgReward[1]
            local getLb = G_addLb(cell, ccp(centerX + G_getW(btn)/2 + 10, numLb:getPositionY() - G_getH(numLb) - 40 ), getlocal("activity_rechargeDouble_get").." "..getItemOther.num, G_getLS(22,18), {anchorCcp=ccp(0,0.5)})
            local itemSp = G_getItemIcon(getItemOther,50,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
            itemSp:setAnchorPoint(ccp(0, 0.5))
            itemSp:setPosition(ccp(getLb:getPositionX() + G_getW(getLb), getLb:getPositionY()))
            itemSp:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(itemSp, 2)

            if vo and vo.acCfg and (vo.acCfg.version == 3 or vo.acCfg.version >= 5 ) then
                getItemOther = cfgReward[2]
                if getItemOther ~= nil then
                    G_addLb(cell, ccp(centerX + G_getW(btn)/2 + getLb:getContentSize().width+10, numLb:getPositionY() - G_getH(numLb) - 40 - 40 ),getItemOther.num, G_getLS(22,18), {anchorCcp=ccp(1,0.5)})
                    -- if vo.acCfg.version == 24 then
                        local itemSp = G_getItemIcon(getItemOther,50,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
                        itemSp:setAnchorPoint(ccp(0, 0.5))
                        itemSp:setPosition(ccp(getLb:getPositionX() + G_getW(getLb), getLb:getPositionY()- 40))
                        itemSp:setTouchPriority(-(self.layerNum-1)*20-3)
                        cell:addChild(itemSp, 2)
                    -- else
                    --     G_addSp(cell, ccp(getLb:getPositionX() + G_getW(getLb), getLb:getPositionY() - 40), getItemOther.pic, {anchorCcp=ccp(0,0.5), scale=0.5})
                    -- end
                end
            end
        end
    end

end

-- 选择大奖的弹板 sid 第几个页签   group 第几组   posId 第几个位置
function acZzjx2Dialog:showRewardSelectDialog(sid, group, posId)
    local function sureFun(tag)
        if tag == nil then
            do return end
        end
        
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.zzjx2 then
                acZzjx2VoApi:updateData(sData.data.zzjx2)
                self:updateUI()
            end
        end

        socketHelper:zzjx2_set(sid, group, posId, tag, realSwitchSubTab)
    end
    local sd=acZzjx2RewardSelectDialog:new()
    sd:init(self.layerNum+1, CCSizeMake(530, 750), sid, group, posId, self.sidTb[sid][group][posId], sureFun)
end

function acZzjx2Dialog:getPayData(useDiscount)
    local vo=acZzjx2VoApi:getAcVo()
    local cfg=vo.acCfg
    local payIdx=1
    for k,v in pairs(cfg.chargeList) do
        if k==self.sid then
            payIdx=cfg.chargeList[k][1].price
            if self.useDiscount[k] and self.useDiscount[k] == true and useDiscount == true then
                payIdx=cfg.chargeList[k][1].discountPrice
            end
        end
    end
    return payIdx
end

function acZzjx2Dialog:updateUI()
    if self.refreshCallFunc then
        self.refreshCallFunc()
    end
    local vo = acZzjx2VoApi:getAcVo()
    local cfg = vo.acCfg
    if self.tv then
        self.tv:reloadData()
    end
end

function acZzjx2Dialog:hideMainUI()
end

