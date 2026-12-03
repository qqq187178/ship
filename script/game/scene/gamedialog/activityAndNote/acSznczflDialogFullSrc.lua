acSznczflDialogFullSrc=commonDialog:new()

function acSznczflDialogFullSrc:new(cb)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.refreshCallFunc = cb

    spriteController:addPlist("public/acTthq/acTthqImage.plist")
    spriteController:addTexture("public/acTthq/acTthqImage.pvr.ccz")
    -- spriteController:addPlist("public/acEaster2021/acEaster2021.plist")
    -- spriteController:addTexture("public/acEaster2021/acEaster2021.pvr.ccz")
    -- spriteController:addPlist("public/acWyjz/acWyjz4.plist")
    -- spriteController:addTexture("public/acWyjz/acWyjz4.pvr.ccz")
    spriteController:addPlist("public/acZzjx2V2/acZzjx2V9_1.plist")
    spriteController:addTexture("public/acZzjx2V2/acZzjx2V9_1.pvr.ccz")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
   -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acsznczfl.plist")
    G_ap("public/acsznczfl")
    G_ap("public/acsznczfl2")
    -- G_ap("public/acCND21/acCND21")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    return nc
end

function acSznczflDialogFullSrc:initTableView(layerNum)
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.sznczfl then
            acSznczflVoApi:updata(sData.data.sznczfl)
            self:initTitle()
        end
    end
    socketHelper:sznczfl_refresh(realSwitchSubTab)
end

function acSznczflDialogFullSrc:initTitle()
    local vo=acSznczflVoApi:getAcVo()

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bottom
    if vo.version == 5 then
        bottom = CCSprite:create("public/acWyjz/ac_fq21_bottom.jpg")
    -- elseif  vo.version == 4 or vo.version == 6  then
    --     bottom = CCSprite:create("public/acWyjz/ac_fq21_bottom.jpg")
    elseif vo.version == 7 or vo.version == 8 or vo.version == 9 then
        -- bottom = CCSprite:createWithSpriteFrameName("ac_3czfl_bottom_bg.png")
        bottom = CCSprite:createWithSpriteFrameName("ac_2022FH_botDecoration.png")
    elseif vo.version == 10 or vo.version == 11 then
        bottom = CCSprite:create("public/acWyjz/ac_gq22_czflBg.jpg")
    elseif vo.version == 12 then
        bottom = CCSprite:create("public/acGroupImages/acGroup_GN7ZN_mainBG.jpg")
    else
        bottom = CCSprite:create("public/acDw2021/ac_dw21_bottom.jpg")
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bottom:setAnchorPoint(ccp(0.5,0))
    bottom:setPosition(G_SW/2,0)
    bottom:setScale(G_SW/bottom:getContentSize().width)
    self.bgLayer:addChild(bottom, 1)
    bottom:setOpacity(0)

    if vo.version == 5  then
        self.bkgW=G_VisibleSizeWidth
        self.bkgH=G_VisibleSizeHeight
        local qxbkg = LuaCCScale9Sprite:createWithSpriteFrameName("acsznczfl_fq_bkg.png",CCRect(1, 1, 1, 1),function()end)
        qxbkg:setContentSize(CCSizeMake(self.bkgW,self.bkgH))
        qxbkg:setAnchorPoint(ccp(0.5,0.5))
        qxbkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5 - 80))
        self.bgLayer:addChild(qxbkg)
    elseif vo.version == 4 or vo.version == 6 then
        self.bkgW=G_VisibleSizeWidth
        self.bkgH=G_VisibleSizeHeight
        local fqbkg = LuaCCScale9Sprite:createWithSpriteFrameName("acsznczfl_fq_bkg.png",CCRect(1, 1, 1, 1),function()end)
        fqbkg:setContentSize(CCSizeMake(self.bkgW,self.bkgH))
        fqbkg:setAnchorPoint(ccp(0.5,0.5))
        fqbkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5 - 80))
        self.bgLayer:addChild(fqbkg)
    -- elseif vo.version == 6 then
    --     self.bkgW=G_VisibleSizeWidth
    --     self.bkgH=G_VisibleSizeHeight
    --     local fqbkg = LuaCCScale9Sprite:createWithSpriteFrameName("nd21_3czfl_timeBg.png",CCRect(1, 1, 1, 1),function()end)
    --     fqbkg:setContentSize(CCSizeMake(self.bkgW,self.bkgH))
    --     fqbkg:setAnchorPoint(ccp(0.5,0.5))
    --     fqbkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5 - 80))
    --     self.bgLayer:addChild(fqbkg)
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local banner 
    if vo.version == 5 then
        banner = CCSprite:create("public/acWyjz/ac_frnd21_znq_Banner.jpg")
    -- elseif  vo.version == 4 or vo.version == 6 then
    --     banner = CCSprite:create("public/acWyjz/ac_spingfe22_Banner.jpg")
    elseif vo.version == 6 then
        banner = CCSprite:create("public/acWyjz/ac_dw22_czflBg.jpg")
    elseif vo.version == 7 or vo.version == 8 or vo.version == 9 then
        banner = CCSprite:create("public/acGroupImages/acGroup_FHJ2022_mainBG.jpg")
    elseif vo.version == 10 then
        banner = CCSprite:create("public/acWyjz/ac_gq22_czflBg.jpg")
    elseif vo.version == 11 then
        banner = CCSprite:create("public/acWyjz/ac_gq22_czflBg.jpg")
    else
        banner = CCSprite:create("public/acGroupImages/acGroupImages_SDczfl.jpg")
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    banner:setAnchorPoint(ccp(0.5,1))
    banner:setPosition(G_SW/2,G_SH-80)
    if vo and (vo.version == 13 or vo.version == 14) then
        banner:setPositionY(G_SH-70)
    end
    banner:setScale(G_SW/banner:getContentSize().width)
    self.bgLayer:addChild(banner, 0)


    self.bkgW=G_VisibleSizeWidth
    self.bkgH=G_VisibleSizeHeight
    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(303, 65, 2, 10),function()end)
    bkg:setContentSize(CCSizeMake(self.bkgW,self.bkgH))
    bkg:setAnchorPoint(ccp(0.5,0.5))
    bkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    bkg:setOpacity(0)
    self.bgLayer:addChild(bkg, 2)
    self.bkg=bkg

    -- 标题背景图
    local titleBg

    -- 活动时间
    local timebgstr = "21znq_3czfl_timeBg.png"
    if vo.version == 7 or vo.version == 8 or vo.version == 9 then
        timebgstr = "ac_2022FH_czflTimeBg.png"
    -- elseif vo.version == 4 or vo.version == 6 then
    --     timebgstr = "spr22_3czfl_timeBg.png"
    elseif vo.version == 6 then
        timebgstr = "22gq_czfl_timeBg.png"
    elseif vo.version == 10 then
        timebgstr = "22gq_czfl_timeBg.png"
    elseif vo.version == 11 then
        timebgstr = "22gq_czfl_timeBg.png"
    elseif vo.version == 12 then
        timebgstr = "22sd_timeBg.png"
    end
    local timeBkg = G_addScale9Sp(self.bkg, ccp(self.bkgW/2, self.bkgH - 105), timebgstr, CCRect(10,10,1,1), CCSizeMake(G_SW-170, 40), {anchorCcp=ccp(0.5,0.5)} )
    local acVo = activityVoApi:getActivityVo("sznczfl")
    local timeLb = nil
    if(acVo)then
        timeLb = GetTTFLabelWrap(getlocal("activity_timeLabel").." : "..activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt),20,CCSizeMake(550,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    end
    timeLb:setPosition(G_getW(timeBkg)/2, G_getH(timeBkg)/2)
    timeLb:setAnchorPoint(ccp(0.5, 0.5))
    timeBkg:addChild(timeLb,2)
    -- timeBkg:setOpacity(0)

    local deslb = G_addWrapLb(timeBkg, ccp(G_getW(timeBkg)/2, G_is5x(-450,-340)), getlocal("ac_sznczfl_lb1",{5,vo.rebateNum,vo.rebateRate*100}), G_getLS(20,18), G_SW-50, {anchorCcp=ccp(0.5, 1),lbType="center"})
    if vo.version == 5 then
        deslb:setString(getlocal("ac_sznczfl_v5_lb1",{5,vo.rebateNum,vo.rebateRate*100}))
    end
    if vo.version == 4 or vo.version == 6 then
        deslb:setString(getlocal("ac_sznczfl_v4_lb1",{5,vo.rebateNum,vo.rebateRate*100}))
    end
    if vo.version == 7 or vo.version == 8 or vo.version == 9 then
        deslb:setString(getlocal("ac_sznczfl_v7_lb1",{5,vo.rebateNum,vo.rebateRate*100}))
    end
    if vo.version == 10 or vo.version == 11 or vo.version == 12 then
        deslb:setString(getlocal("ac_sznczfl_v7_lb1",{5,vo.rebateNum,vo.rebateRate*100}))
    end
    local function touch(tag,object)
        local param1=vo.rebateNum
        local param2=tostring(vo.rebateRate*100)
        print("......s.....",param1,param2,getlocal("ac_sznczfl_info1",{param1,param2}))
        local tabStr={"\n",getlocal("ac_sznczfl_info3"),"\n",getlocal("ac_sznczfl_info2"),"\n",getlocal("ac_sznczfl_info1",{param1,param2}),"\n"}
        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,22)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1, 0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(self.bkgW - 20, timeBkg:getPositionY()))
    bkg:addChild(menuDesc)

    self.tvH=self.bkgH-90
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bkgW,self.tvH),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,10))
    self.bkg:addChild(tv)
    self.tv=tv

    return self.bgLayer
end

function acSznczflDialogFullSrc:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.bkgW,self.tvH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local vo = acSznczflVoApi:getAcVo()

        -- local descBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_zzjx2_v4_dtitleBg.png", CCRect(212, 80, 1, 1), function()end)
        -- descBg:setContentSize(CCSizeMake(600,205))
        -- descBg:setAnchorPoint(ccp(0.5,1))
        -- descBg:setPosition(self.bkgW/2,self.tvH-550)
        -- cell:addChild(descBg,1)
        local descBgStr = "22sd_dtitlebg.png"
        -- if vo.version == 11 then
        --     descBgStr = "zhp_czfl_dtitlebg2.png"
        -- end
        local descBg = G_addSp(cell, ccp(self.bkgW/2,self.tvH-G_is5x(550,450)), descBgStr, {anchorCcp=ccp(0.5,1)})

        local lb2 = GetTTFLabelWrap(getlocal("ac_sznczfl_lb2",{vo.rebateNum}),G_getLS(G_t5,16),CCSizeMake(290,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb2:setAnchorPoint(ccp(0.5,0.5))
        lb2:setPosition(descBg:getContentSize().width/2,descBg:getContentSize().height-25)
        lb2:setColor(ccc3(236, 214, 171))
        descBg:addChild(lb2)

        local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("spr22_3czfl_timeBg.png", CCRect(68, 18, 2, 2), function()end)
        cellBg:setContentSize(CCSizeMake(G_getLS(300,450),cellBg:getContentSize().height))
        cellBg:setAnchorPoint(ccp(0.5,0.5))
        cellBg:setPosition(descBg:getContentSize().width/2,descBg:getContentSize().height/2+20)
        descBg:addChild(cellBg,1)
        cellBg:setOpacity(0)

        local goldSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldSp:setAnchorPoint(ccp(1,0.5))
        goldSp:setPosition(cellBg:getContentSize().width-25,cellBg:getContentSize().height/2)
        goldSp:setScale(1.1)
        cellBg:addChild(goldSp)

        local gemsFontLb = GetTTFLabelWrap(getlocal("ac_sznczfl_needGems"),G_getLS(G_t5,16),CCSizeMake(G_getLS(200,300),0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
        gemsFontLb:setAnchorPoint(ccp(1,0.5))
        gemsFontLb:setPosition(goldSp:getPositionX()-goldSp:getContentSize().width*goldSp:getScale()-10,cellBg:getContentSize().height/2)
        cellBg:addChild(gemsFontLb)

        local numLb=GetBMLabel((vo.rebateRate*100).."%",G_FontAlliance,25)
        numLb:setAnchorPoint(ccp(1,0.5))
        numLb:setPosition(descBg:getContentSize().width/2,cellBg:getPositionY()-cellBg:getContentSize().height/2-45)
        numLb:setScale(0.35)
        descBg:addChild(numLb)

        local numLb2 = GetTTFLabel(getlocal("ac_sznczfl_lb5"),G_getLS(23,20))
        numLb2:setAnchorPoint(ccp(0,0.5))
        numLb2:setPosition(numLb:getPositionX()+10,numLb:getPositionY())
        descBg:addChild(numLb2)

        local function drawFun(tag,object)
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.sznczfl then
                    acSznczflVoApi:updata(sData.data.sznczfl)
                    FormatItem2(sData.data.sznczfl.reward,true,true)
                    self:update()
                end
            end
            socketHelper:sznczfl_rebate(realSwitchSubTab)
        end

        local function buyGems()
            self:close()
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end
        local buyItem
        local btnEnabled=true
        local btnY = G_SH - G_is5x(1000,900)

        local btnStr1, btnStr2 = "ac_zzjx2_longbtn.png", "ac_zzjx2_longbtn_bl.png"
        if vo.version == 11 then
            btnStr1, btnStr2 = "newUI_btn8.png", "newUI_btn7.png"
        end

        if vo.gems>0 then
            buyItem=GetButtonItem(btnStr1,btnStr1,btnStr1,drawFun,1,getlocal("ac_anniversary2_btn_get"),G_getLS(23,18))
        elseif vo.cn>=vo.rebateNum then
            btnEnabled=false
            buyItem=GetButtonItem(btnStr2,btnStr2,btnStr2,drawFun,1,getlocal("backstage30005"),G_getLS(23,18))
        else
            buyItem=GetButtonItem(btnStr2,btnStr2,btnStr2,buyGems,1,getlocal("ac_anniversary2_btn_gocharge"),G_getLS(23,18))
        end
        buyItem:setAnchorPoint(ccp(0.5,0))
        buyItem:setPosition(self.bkgW*0.5, btnY)
        local buyBtn = CCMenu:createWithItem(buyItem)
        buyBtn:setPosition(0,0)
        buyBtn:setTouchPriority(-(self.layerNum-1)*20-4)
        cell:addChild(buyBtn)
        buyItem:setEnabled(btnEnabled)

        local btnLb = GetTTFLabel(getlocal("ac_sznczfl_lb3",{vo.gems}),G_t5)
        btnLb:setAnchorPoint(ccp(0.5,0))
        btnLb:setPosition(ccp(self.bkgW*0.5-10, buyItem:getPositionY() + G_getH(buyItem) + 5))
        cell:addChild(btnLb)

        local goldSp1 = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldSp1:setAnchorPoint(ccp(0,0.5))
        goldSp1:setPosition(btnLb:getPositionX()+btnLb:getContentSize().width/2+5,btnLb:getPositionY()+btnLb:getContentSize().height/2)
        cell:addChild(goldSp1)

        local btnLb2 = GetTTFLabelWrap(getlocal("ac_sznczfl_lb4"),G_getLS(22,16),CCSizeMake(self.bkgW-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        btnLb2:setAnchorPoint(ccp(0.5,0.5))
        btnLb2:setPosition(self.bkgW*0.5, btnY - 20)
        btnLb2:setColor(G_weakWarningColor)
        cell:addChild(btnLb2)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acSznczflDialogFullSrc:update()
    if self.refreshCallFunc then
        self.refreshCallFunc()
    end
    if self.tv then
        self.tv:reloadData()
    end
end

function acSznczflDialogFullSrc:hideMainUI()
end

function acSznczflDialogFullSrc:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    if self.refreshCallFunc then
        self.refreshCallFunc()
    end
    self=nil
    G_rp("public/acsznczfl")
    spriteController:removePlist("public/acTthq/acTthqImage.plist")
    spriteController:removeTexture("public/acTthq/acTthqImage.pvr.ccz")
    -- spriteController:removePlist("public/acEaster2021/acEaster2021.plist")
    -- spriteController:removeTexture("public/acEaster2021/acEaster2021.pvr.ccz")
    -- spriteController:removePlist("public/acWyjz/acWyjz4.plist")
    -- spriteController:removeTexture("public/acWyjz/acWyjz4.pvr.ccz")
    -- spriteController:removePlist("public/acZzjx2V2/acZzjx2V2.plist")
    -- spriteController:removeTexture("public/acZzjx2V2/acZzjx2V2.pvr.ccz")
    spriteController:removePlist("public/acZzjx2V2/acZzjx2V9_1.plist")
    spriteController:removeTexture("public/acZzjx2V2/acZzjx2V9_1.pvr.ccz")
    -- G_rj("public/acWyjz/ac_frnd21_qxhd_Banner.jpg")
    -- G_rj("public/acWyjz/ac_qx21_bottom.jpg")
    -- G_rj("public/acWyjz/ac_frnd21_fqhd_Banner.jpg")
    G_rj("public/acWyjz/ac_fq21_bottom.jpg")
    G_rj("public/acGroupImages/acGroup_SprintOut2022_mainBG.jpg")
    -- G_rp("public/acCND21/acCND21")
end





