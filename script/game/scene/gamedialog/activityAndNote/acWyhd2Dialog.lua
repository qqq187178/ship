acWyhd2Dialog=commonDialog:new()

function acWyhd2Dialog:new(closeCallFunc)
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil

    self.closeCallFunc=closeCallFunc

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/acWyjz/acWyjz.plist")
    spriteController:addTexture("public/acWyjz/acWyjz.pvr.ccz")
    spriteController:addPlist("public/acWyjz/acWyjz2.plist")
    spriteController:addTexture("public/acWyjz/acWyjz2.pvr.ccz")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    G_ap("public/acWyjz/acWyjz5")

    return nc
end 

function acWyhd2Dialog:initTableView()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.wyhd then
            acWyhdVoApi:updateData(sData.data.wyhd) 
            self:initTitle()
        end
    end
    socketHelper:wyhd_refresh(realSwitchSubTab)
end

function acWyhd2Dialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo = acWyhdVoApi:getAcVo()

    --屏蔽层
    local topForbidBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    topForbidBg2:setTouchPriority(-(self.layerNum-1)*20-3)
    topForbidBg2:setContentSize(CCSizeMake(G_SW,350))--480
    topForbidBg2:setVisible(false)
    topForbidBg2:setAnchorPoint(ccp(1,1))
    topForbidBg2:setPosition(G_SW,G_SH)--150
    self.bgLayer:addChild(topForbidBg2,21)
    if vo.version == 1 then
        local titleBg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-5), "ac_wyjz_TitleBg.png", {anchorCcp=ccp(0.5,1)})

        -- 关闭按钮
        local function close()
            PlayEffect(audioCfg.mouseClick)
            if self.closeCallFunc then
                self.closeCallFunc()
            end
            self:close()
        end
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
        self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        self.closeBtn:setPosition(ccp(G_getW(titleBg) - 5, G_getH(titleBg)-10))
        titleBg:addChild(self.closeBtn, 3)
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bannerPic
    if  vo.version == 1 then 
        bannerPic =CCSprite:create("public/acWyjz/ac_wyhd_banner2.jpg")
    elseif vo.version == 2 or vo.version == 3 then
        bannerPic =CCSprite:create("public/acWyjz/ac_wyhd_banner2_2.jpg")
    else
        bannerPic =CCSprite:create("public/acWyjz/ac_wyhd_banner2.jpg")
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bannerPic:setAnchorPoint(ccp(0.5,1))
    bannerPic:setPosition(G_SW/2, G_SH - 80)
    self.bgLayer:addChild(bannerPic,5)

    local timeBkg = G_addScale9Sp(bannerPic, ccp(G_getW(bannerPic)/2, (G_getH(bannerPic))), "ac_wyhd_grayBg.png", CCRect(1,1,1,1), CCSizeMake(G_getW(bannerPic) , 55), {anchorCcp=ccp(0.5,1)} )
    local timeLb1,timeLb2 = G_addAcTime(timeBkg, vo.st, vo.acEt, ccp(G_getW(timeBkg)/2, (G_getH(timeBkg)-5)), {anchorCcp=ccp(0.5,1),type=1,fsize=G_getLS(20,14)})
    timeLb1:setColor(G_attributeColor)
    timeLb2:setColor(G_attributeColor)
    if  vo.version == 1 then 
        G_addInfoBtn(bannerPic, self.layerNum, ccp(G_SW - 25, G_getH(bannerPic)-25), 2, "ac_wyhd2_info",{touchNum=5, scale=1,childNum=5})
    elseif vo.version == 2 then
        G_addInfoBtn(bannerPic, self.layerNum, ccp(G_SW - 25, G_getH(bannerPic)-25), 2, "ac_wyhd2_v2_info",{touchNum=5, scale=1,childNum=5})
    elseif vo.version == 3 then
        G_addInfoBtn(bannerPic, self.layerNum, ccp(G_SW - 25, G_getH(bannerPic)-25), 2, "ac_wyhd2_v3_info",{touchNum=5, scale=1,childNum=5})
    else
        G_addInfoBtn(bannerPic, self.layerNum, ccp(G_SW - 25, G_getH(bannerPic)-25), 2, "ac_wyhd2_info",{touchNum=5, scale=1,childNum=5})
    end
    G_addItem(bannerPic, self.layerNum, ccp(45,50), 40, FormatItem(vo.acCfg.changeItem2,nil,true)[1], {anchorCcp=ccp(1,0.5),isShowNum=false,isNoBg=true,isHideInfoPanelNum=true,touchNum=5})
    self.item1Lb = G_addLb(bannerPic, ccp(50,50), getlocal("ac_docksupervisor_tab1_xiaohao",{bagVoApi:getItemNumId(FormatItem(vo.acCfg.changeItem2,nil,true)[1].id)}), G_getLS(20,14), {anchorCcp=ccp(0,0.5)})

    G_addItem(bannerPic, self.layerNum, ccp(45,20), 40, FormatItem(vo.acCfg.changeItem2,nil,true)[2], {anchorCcp=ccp(1,0.5),isShowNum=false,isNoBg=true,isHideInfoPanelNum=true,touchNum=5})
    self.item2Lb = G_addLb(bannerPic, ccp(50,20), getlocal("ac_docksupervisor_tab1_xiaohao",{bagVoApi:getItemNumId(FormatItem(vo.acCfg.changeItem2,nil,true)[2].id)}), G_getLS(20,14), {anchorCcp=ccp(0,0.5)})


    G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH-240), "wyhd_bg_image.png", CCRect(2,2,1,1), CCSizeMake(G_SW, G_SH-240), {anchorCcp=ccp(0.5,1)})

    self.tvLen=#vo.acCfg.shopList
    self.tvH=165
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self:getItemListAndRefresh(false)
    self.tv = G_addTv(self.bgLayer, ccp(0,0), self.layerNum, CCSizeMake(G_SW, G_SH-80-260), callFun, callFun2, self.tvH, self.tvLen)
end

function acWyhd2Dialog:tvHandler(cell,idx,cellH)
    local vo = acWyhdVoApi:getAcVo()
    idx = idx + 1
    local rewardTb = self.checkedItem
    if idx > #self.checkedItem then
        rewardTb = self.otherItem
        idx = idx - #self.checkedItem
    end
    local itemLimit
    if rewardTb[idx].limit ~= nil then
        itemLimit = rewardTb[idx].limit
    else
        itemLimit = 9999999
    end

    local cellBkg
    if vo.version == 1 then
        cellBkg = G_addSp(cell, ccp(G_SW/2,cellH/2), "ac_wyhd_cellBkg.png", {anchorCcp=ccp(0.5,0.5)})
    elseif vo.version == 2 or vo.version == 3 then
        cellBkg = G_addSp(cell, ccp(G_SW/2,cellH/2), "ac_wyhd_cellBkg_2.png", {anchorCcp=ccp(0.5,0.5)})
    else
        cellBkg = G_addSp(cell, ccp(G_SW/2,cellH/2), "ac_wyhd_cellBkg.png", {anchorCcp=ccp(0.5,0.5)})
    end

    --兑换次数、物品、checkbox
    if rewardTb[idx].limit ~= nil then
        G_addLb(cellBkg, ccp(10,G_getH(cellBkg)-15), getlocal("activity_jnbsd_list_desc",{vo.shop[rewardTb[idx].index],itemLimit}), G_getLS(20,14), {anchorCcp=ccp(0,0.5)})
    end

    for k, v in pairs(FormatItem(rewardTb[idx].reward,nil,true)) do
        local item = G_addItem(cellBkg, self.layerNum, ccp(10 + (k-1)*90,85), 70, v, {anchorCcp=ccp(0,0.5),isShowNum=true,touchNum=2})
        if v.type == "p" then
            G_showPropDetail2(v.key,item,nil,nil,self.layerNum+1,nil,0,nil,-(self.layerNum-1)*20-2)--宝箱
        end
    end

    local function clickCheckBox()
        if acWyhdVoApi:getCheckTb(rewardTb[idx].index) == 1 then
            acWyhdVoApi:setCheckTb(rewardTb[idx].index,0)
            self:getItemListAndRefresh(true)
        else
            acWyhdVoApi:setCheckTb(rewardTb[idx].index,1)
            self:getItemListAndRefresh(true)
        end
    end
    local checkBkg = G_addSp(cellBkg, ccp(0,0), "ac_wyhd_0.png", {anchorCcp=ccp(0,0),opacity=0,scale=1.4})
    if acWyhdVoApi:getCheckTb(rewardTb[idx].index) == 1 then
        G_addSp(checkBkg, ccp(10,G_getH(checkBkg)/2), "ac_wyhd_3.png", {anchorCcp=ccp(0,0.5),layerNum=self.layerNum,callFun=clickCheckBox,touchNum=1})
    else
        G_addSp(checkBkg, ccp(10,G_getH(checkBkg)/2), "ac_wyhd_4.png", {anchorCcp=ccp(0,0.5),layerNum=self.layerNum,callFun=clickCheckBox,touchNum=1})
    end
    G_addLb(checkBkg, ccp(40,G_getH(checkBkg)/2), getlocal("ac_hljf_lab2",{rewardTb[idx].index}), G_getLS(14,10), {anchorCcp=ccp(0,0.5),fColor=G_littleBtnColor})

    --物品价格、兑换按钮
    local itemY = 60
    local btnEnable = true
    local canBuyNum = nil
    local myItem1Num = bagVoApi:getItemNumId(FormatItem(vo.acCfg.changeItem2,nil,true)[1].id)
    local myItem2Num = bagVoApi:getItemNumId(FormatItem(vo.acCfg.changeItem2,nil,true)[2].id)
    if rewardTb[idx].num2~=nil then
        G_addItem(cellBkg, self.layerNum, ccp(G_getW(cellBkg)-100,G_getH(cellBkg)-60), 40, FormatItem(vo.acCfg.changeItem2,nil,true)[2], {anchorCcp=ccp(1,0.5),isShowNum=false,isNoBg=true,isHideInfoPanelNum=true,touchNum=5})
        G_addLb(cellBkg, ccp(G_getW(cellBkg)-95,G_getH(cellBkg)-60), getlocal("ac_docksupervisor_tab1_xiaohao",{rewardTb[idx].num2}), G_getLS(20,14), {anchorCcp=ccp(0,0.5)})
        itemY = 25
        if myItem2Num < rewardTb[idx].num2 then
            btnEnable = false
            canBuyNum = 0
        else
            canBuyNum = math.floor(myItem2Num/rewardTb[idx].num2)
        end
    end
    if rewardTb[idx].num1~=nil then
        G_addItem(cellBkg, self.layerNum, ccp(G_getW(cellBkg)-100,G_getH(cellBkg)-itemY), 40, FormatItem(vo.acCfg.changeItem2,nil,true)[1], {anchorCcp=ccp(1,0.5),isShowNum=false,isNoBg=true,isHideInfoPanelNum=true,touchNum=5})
        G_addLb(cellBkg, ccp(G_getW(cellBkg)-95,G_getH(cellBkg)-itemY), getlocal("ac_docksupervisor_tab1_xiaohao",{rewardTb[idx].num1}), G_getLS(20,14), {anchorCcp=ccp(0,0.5)})
        if myItem1Num < rewardTb[idx].num1 then
            btnEnable = false
            canBuyNum = 0
        else
            if (canBuyNum ~= nil and math.floor(myItem1Num/rewardTb[idx].num1) < canBuyNum) or canBuyNum == nil then
                canBuyNum = math.floor(myItem1Num/rewardTb[idx].num1)
            end
        end
    end

    canBuyNum = math.min(canBuyNum,(itemLimit - vo.shop[rewardTb[idx].index]))
    if canBuyNum < 1 then
        btnEnable = false
    end

    local function exchangeBtn()
        local cfg = rewardTb[idx]
        local getNum = vo.shop[rewardTb[idx].index]--已兑换数量

            local pNumTb = {bagVoApi:getItemNumId(FormatItem(vo.acCfg.changeItem2,nil,true)[1].id),bagVoApi:getItemNumId(FormatItem(vo.acCfg.changeItem2,nil,true)[2].id)}

            local maxBuyNum = canBuyNum
            local reward = FormatItem(cfg.reward,nil,true)
            local buyItem
            for k,v in pairs(reward) do
                if v then
                    buyItem = v
                end
            end
            local function sureToBuy(buyNum)

                local function requestBackFun()
                    self:updateUI()
                end
                acWyhdVoApi:exchange(cfg.index,buyNum,requestBackFun)
            end
            -- print("~~~~~~~~~maxBuyNum: ", maxBuyNum)
            local costTb = {}
            if cfg.num1~=nil and (cfg.num1 > 0) then
                costTb.p1 = cfg.num1
            end
            if cfg.num2~=nil and cfg.num2 > 0 then
                costTb.p2 = cfg.num2
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acWyhdExchangeSDialog"
            local sd=acWyhdExchangeSDialog:new()
            sd:init(self.layerNum+1,buyItem,costTb,sureToBuy,maxBuyNum,1,getlocal("code_gift"))
    end
    G_addBtn(cellBkg, self.layerNum, ccp(G_getW(cellBkg)-95,10), getlocal("code_gift"), "BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", exchangeBtn, {anchorCcp=ccp(0.5,0),enabled=btnEnable})
    

end

function acWyhd2Dialog:getItemListAndRefresh(flag)
    local vo = acWyhdVoApi:getAcVo()
    self.checkedItem = {}
    self.otherItem = {}

    if vo == nil or vo.acCfg == nil or vo.acCfg.shopList == nil then
        return
    end
    for k,v in pairs(vo.acCfg.shopList) do
        local itemChecked = acWyhdVoApi:getCheckTb(k)--flag初始为0，为未勾选状态.
        if itemChecked == 1 then
            table.insert(self.checkedItem, v)
        elseif itemChecked == 0 then
            table.insert(self.otherItem, v)
        end
    end
    
    if flag == true then
        self:updateUI()
    end

    return self.checkedItem
end

function acWyhd2Dialog:updateUI()
    local vo = acWyhdVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          --在此刷新
          if acWyhd2Dialog:checkCanRefresh() == true then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
            self.item1Lb:setString(getlocal("ac_docksupervisor_tab1_xiaohao",{bagVoApi:getItemNumId(FormatItem(vo.acCfg.changeItem2,nil,true)[1].id)}))
            self.item2Lb:setString(getlocal("ac_docksupervisor_tab1_xiaohao",{bagVoApi:getItemNumId(FormatItem(vo.acCfg.changeItem2,nil,true)[2].id)}))
          end
        end
    end
end

function acWyhd2Dialog:dispose()
    spriteController:removePlist("public/acWyjz/acWyjz.plist")
    spriteController:removeTexture("public/acWyjz/acWyjz.pvr.ccz")
    spriteController:removePlist("public/acWyjz/acWyjz2.plist")
    spriteController:removeTexture("public/acWyjz/acWyjz2.pvr.ccz")
    G_rp("public/acWyjz/acWyjz5")

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acWyhd2Dialog:refreshIconTipVisible()

end

function acWyhd2Dialog:hideMainUI()

end