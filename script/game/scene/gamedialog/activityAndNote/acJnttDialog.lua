-- 金牛踏蹄
acJnttDialog=commonDialog:new()

function acJnttDialog:new(refreshCallFunc)
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.bannerHeight = nil
    self.initTime = nil
    self.refreshCallFunc=refreshCallFunc

    spriteController:addPlist("public/acXsndV2/acXsndV2.plist")
    spriteController:addTexture("public/acXsndV2/acXsndV2.pvr.ccz")
    spriteController:addPlist("public/signTotal/signTotalImage.plist")
    spriteController:addTexture("public/signTotal/signTotalImage.pvr.ccz")
    spriteController:addPlist("public/acJnttV2/acJnttV2.plist")
    spriteController:addTexture("public/acJnttV2/acJnttV2.pvr.ccz")
    spriteController:addPlist("public/acJnttV2/acJnttV9.plist")
    spriteController:addTexture("public/acJnttV2/acJnttV9.pvr.ccz")
    spriteController:addPlist("public/acJnttV2/acJnttV2Eff.plist")
    spriteController:addTexture("public/acJnttV2/acJnttV2Eff.pvr.ccz")
    spriteController:addPlist("public/acWyjz/acWyjz.plist")
    spriteController:addTexture("public/acWyjz/acWyjz.pvr.ccz")
    spriteController:addPlist("public/acWyjz/acWyjz2.plist")
    spriteController:addTexture("public/acWyjz/acWyjz2.pvr.ccz")
    spriteController:addPlist("public/acWyjz/acWyjz3.plist")
    spriteController:addTexture("public/acWyjz/acWyjz3.pvr.ccz")
    spriteController:addPlist("public/acWyjz/acWyjz4.plist")
    spriteController:addTexture("public/acWyjz/acWyjz4.pvr.ccz")
    spriteController:addPlist("public/newYearImages_2021/newYearImages_2021.plist")
    spriteController:addTexture("public/newYearImages_2021/newYearImages_2021.png")

    return nc
end 

function acJnttDialog:initTableView()
    local function realSwitchSubTab()
        self.initTime = base.serverTime
        if self:checkCanRefresh() == true then
            self:initTitle()
        end
    end
    acJnttVoApi:requestInitData(realSwitchSubTab)
end

function acJnttDialog:initTitle()
    local vo=acJnttVoApi:getAcVo()

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    if self.closeBtnItem then
        if vo and vo.acCfg and (vo.acCfg.version and vo.acCfg.version < 4) then
            self.closeBtnItem:setVisible(false)
            self.closeBtnItem:setEnabled(false)
        end
    end
    -- 标题背景
    local titleBg
    if vo and vo.acCfg and vo.acCfg.version == 1 then
        titleBg = G_addSp_noPlist(self.bgLayer, "public/newYearImages_2021/ac_newYear2021_titleBg.png", ccp(G_VisibleSizeWidth*0.5,G_SH), {anchorCcp=ccp(0.5,1), childNum=1})
    elseif vo and vo.acCfg and vo.acCfg.version == 2 then
        titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_jntt_v2_titleBg.png",CCRect(318, 78, 2, 1),function()end);--78
        titleBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,625))
        titleBg:setAnchorPoint(ccp(0.5,1))
        titleBg:setPosition(G_SW/2,G_SH)
        self.bgLayer:addChild(titleBg)
        local fillBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_jntt_v2_fill.png",CCRect(1, 1, 1, 1),function()end);--78
        fillBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_SH - 625))
        fillBg:setAnchorPoint(ccp(0.5,1))
        fillBg:setPosition(G_SW/2,G_SH - 625)
        self.bgLayer:addChild(fillBg)
    elseif vo and vo.acCfg and vo.acCfg.version == 3 then
        titleBg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-5), "ac_wyjz_TitleBg.png", {anchorCcp=ccp(0.5,1),childNum=1})
    end

    -- 关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        if self.closeCallFunc then
            self.closeCallFunc()
        end
        self:close()
    end
    local closeBtnItem
    if vo and vo.acCfg and vo.acCfg.version == 1 then
        closeBtnItem = GetButtonItem("ac_newYear2021_closeBtn.png", "ac_newYear2021_closeBtn.png", "ac_newYear2021_closeBtn.png", close, nil, nil, nil);
        closeBtnItem:setPosition(0, 0)
        closeBtnItem:setAnchorPoint(CCPointMake(1,0.5))
        self.closeBtn = CCMenu:createWithItem(closeBtnItem)
        self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        self.closeBtn:setPosition(ccp(G_getW(titleBg) - 25, G_getH(titleBg)/2))
        titleBg:addChild(self.closeBtn, 3)
    elseif vo and vo.acCfg and vo.acCfg.version == 2 then
        closeBtnItem = GetButtonItem("ac_jntt_v2_closeBtn.png", "ac_jntt_v2_closeBtn_down.png", "ac_jntt_v2_closeBtn_down.png", close, nil, nil, nil);
        closeBtnItem:setPosition(0, 0)
        closeBtnItem:setAnchorPoint(CCPointMake(1,1))
        self.closeBtn = CCMenu:createWithItem(closeBtnItem)
        self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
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
        closeBtnItem = GetButtonItem("ac_wyjz_closeBtn2.png", "ac_wyjz_closeBtn1.png", "ac_wyjz_closeBtn1.png", close, nil, nil, nil);
        closeBtnItem:setPosition(0, 0)
        closeBtnItem:setAnchorPoint(CCPointMake(1,1))
        self.closeBtn = CCMenu:createWithItem(closeBtnItem)
        self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        self.closeBtn:setPosition(ccp(G_getW(titleBg) - 5, G_getH(titleBg)-10))
        titleBg:addChild(self.closeBtn, 3)
    end
    

    -- 标题颜色
    --self.titleLabel:setColor(ccc3(255, 231, 183))


    local sy=G_VisibleSizeHeight-80
    local fontSize = G_getLS(20, 14)

    -- banner
    local bannerBkg
    if vo and vo.acCfg and vo.acCfg.version == 1 then
        bannerBkg = G_addSp_noPlist(self.bgLayer, "public/newYearImages_2021/newYearBanner_jntt.png", ccp(G_VisibleSizeWidth*0.5,sy + 5), {anchorCcp=ccp(0.5,1), childNum=1, touchNum=4, layerNum=self.layerNum})
        self.bannerHeight = G_getH(bannerBkg, 1)
    elseif vo and vo.acCfg and vo.acCfg.version == 2 then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        bannerBkg =CCSprite:create("public/acJnttV2/ac_jntt_v2_BANNER.jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        bannerBkg:setAnchorPoint(ccp(0.5,1))
        bannerBkg:setPosition(G_SW/2,G_SH-80)
        self.bgLayer:addChild(bannerBkg)
        self.bannerHeight = G_getH(bannerBkg, 1)
    elseif vo and vo.acCfg and vo.acCfg.version == 3 then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        bannerBkg =CCSprite:create("public/acWyjz/ac_jntt_Banner_v3.jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        bannerBkg:setAnchorPoint(ccp(0.5,1))
        bannerBkg:setPosition(G_SW/2,G_SH-80)
        self.bgLayer:addChild(bannerBkg,2)
        self.bannerHeight = G_getH(bannerBkg, 1)
    elseif vo and vo.acCfg and vo.acCfg.version == 4 then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        bannerBkg =CCSprite:create("public/acJnttV2/ac_jntt_v4_BANNER.jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        bannerBkg:setAnchorPoint(ccp(0.5,1))
        bannerBkg:setPosition(G_SW/2,G_SH-80)
        self.bgLayer:addChild(bannerBkg)
        self.bannerHeight = G_getH(bannerBkg, 1)
    elseif vo and vo.acCfg and vo.acCfg.version == 5 then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        bannerBkg =CCSprite:create("public/acWyjz/ac_frnd21_jntt_Banner.jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        bannerBkg:setAnchorPoint(ccp(0.5,1))
        bannerBkg:setPosition(G_SW/2,G_SH-80)
        self.bgLayer:addChild(bannerBkg)
        self.bannerHeight = G_getH(bannerBkg, 1)
    elseif vo and vo.acCfg and vo.acCfg.version == 6 then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        bannerBkg =CCSprite:create("public/newYearImages_2021/ac_Jntt_v6_titleBg.jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        bannerBkg:setAnchorPoint(ccp(0.5,1))
        bannerBkg:setPosition(G_SW/2,G_SH-80)
        self.bgLayer:addChild(bannerBkg)
        self.bannerHeight = G_getH(bannerBkg, 1)
    elseif vo and vo.acCfg and vo.acCfg.version == 7 then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        bannerBkg =CCSprite:create("public/newYearImages_2021/ac_Jntt_v7_titleBg.jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        bannerBkg:setAnchorPoint(ccp(0.5,1))
        bannerBkg:setPosition(G_SW/2,G_SH-80)
        self.bgLayer:addChild(bannerBkg)
        self.bannerHeight = G_getH(bannerBkg, 1)
    elseif vo and vo.acCfg and vo.acCfg.version == 8 then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        bannerBkg =CCSprite:create("public/newYearImages_2021/ac_Jntt_v8_titleBg.jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        bannerBkg:setAnchorPoint(ccp(0.5,1))
        bannerBkg:setPosition(G_SW/2,G_SH-80)
        self.bgLayer:addChild(bannerBkg)
        self.bannerHeight = G_getH(bannerBkg, 1)
    elseif vo and vo.acCfg and (vo.acCfg.version == 9 or vo.acCfg.version >= 10) then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        bannerBkg =CCSprite:create("public/newYearImages_2021/ac_Jntt_v9_titleBg.jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        bannerBkg:setAnchorPoint(ccp(0.5,1))
        bannerBkg:setPosition(G_SW/2,G_SH-80)
        self.bgLayer:addChild(bannerBkg)
        self.bannerHeight = G_getH(bannerBkg, 1)
    end
    
    
    -- 底图
    if vo and vo.acCfg and vo.acCfg.version == 1 then
        G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth / 2, 0), "ac_newYear2021_contentBg.png", CCRect(320,295,1,1), CCSizeMake(G_VisibleSizeWidth , bannerBkg:getPositionY() - self.bannerHeight), {anchorCcp=ccp(0.5, 0), childNum=1})
    elseif vo and vo.acCfg and vo.acCfg.version == 2 then
    end

    -- 活动时间和领奖时间
	local timebg=G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth / 2, sy), "ac_wyhd_grayBg.png", CCRect(2,2,2,2), CCSizeMake(G_VisibleSizeWidth - 20 , 60), {anchorCcp=ccp(0.5,1), childNum=2} )
    -- if vo and vo.acCfg and vo.acCfg.version == 1 then
    --     G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, timebg:getContentSize().height - 5), getlocal("activity_timeLabel").." : "..acJnttVoApi:getTimeStr(), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})
    --     G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, 5), getlocal("recRewardTime").." : "..acJnttVoApi:getRewardTimeStr(), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})
    -- elseif vo and vo.acCfg and (vo.acCfg.version == 2 or vo.acCfg.version == 3 or vo.acCfg.version == 4 or vo.acCfg.version == 5 or vo.acCfg.version == 6 or vo.acCfg.version == 7 or (vo.acCfg.version == 8 or vo.acCfg.version == 9 or vo.acCfg.version >= 10)) then
    --     timebg:setOpacity(0)
    --     local timeLb,timeLb2 = G_addAcTime(timebg, vo.st, vo.st + 24*60*60*vo.acCfg.taskDays-1, ccp(G_SW/2, timebg:getContentSize().height - 5), {anchorCcp=ccp(0.5,1), type=1, fsize=22, fColor=G_attributeColor})
    --     timeLb:setColor(G_attributeColor)
    --     timeLb2:setColor(G_attributeColor)
    -- end

    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, timebg:getContentSize().height - 5), getlocal("activity_timeLabel"), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})
    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, 5), acJnttVoApi:getTimeStr(), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})

    -- i
    local infoStr
    local infoNum 
    local infoParam
    local boxNeedScore = vo.acCfg.boxNeedScore[1]
    if vo and vo.acCfg and vo.acCfg.version == 1 then
        infoStr = "ac_jntt_info"
        infoNum = 4
        infoParam = {{}, {}, {}, {boxNeedScore}}
    elseif vo and vo.acCfg and vo.acCfg.version == 2 then
        infoStr = "ac_jntt_info"
        infoNum = 4
    elseif vo and vo.acCfg and vo.acCfg.version == 3 then
        infoStr = "ac_jntt_v3_info"
        infoNum = 4
    elseif vo and vo.acCfg and (vo.acCfg.version == 4  or vo.acCfg.version == 5) then
        infoStr = "ac_jntt_info"
        infoNum = 4
    elseif vo and vo.acCfg and vo.acCfg.version == 6 then
        infoStr = "ac_jntt_v6_info"
        infoNum = 4
    elseif vo and vo.acCfg and vo.acCfg.version == 7 then
        infoStr = "ac_jntt_v7_info"
        infoNum = 4
    elseif vo and vo.acCfg and vo.acCfg.version == 8 then
        infoStr = "ac_jntt_v8_info"
        infoNum = 6
    elseif vo and vo.acCfg and vo.acCfg.version == 9 then
        infoStr = "ac_jntt_v9_info"
        infoNum = 6
    elseif vo and vo.acCfg and vo.acCfg.version >= 10 then
        local acProp = acJnttVoApi:getAcProp()
        infoStr = "ac_jntt_v13_info"
        infoParam = {{}, {acProp.name}, {}, {acProp.name}}
        infoNum = 6
    end
    G_addInfoBtn(timebg, self.layerNum, ccp(G_getW(timebg) - 25, G_getH(timebg)/2), infoNum, infoStr, {childNum=5, anchorCcp=ccp(1, 0.5), paramTb=infoParam})

    -- 宝箱数量
    local boxNum, needScore, leftScore = acJnttVoApi:getCurBoxNum()
    if vo and vo.acCfg and (vo.acCfg.version == 8 or vo.acCfg.version == 9 or vo.acCfg.version >= 10) then
        local boxNumLbPos = ccp(170, G_getH(bannerBkg) - 230)
        local boxNumLbPos2 = ccp(G_getW(bannerBkg) - 80, G_getH(bannerBkg) - 230)
        G_addSp(bannerBkg,boxNumLbPos,"ac_jntt_v8_numBg.png",({anchorCcp=ccp(0.5, 0)}))
        G_addSp(bannerBkg,boxNumLbPos2,"ac_jntt_v8_numBg.png",({anchorCcp=ccp(0.5, 0)}))
        self.boxNumLb = G_addLb(bannerBkg, boxNumLbPos, boxNum.."/"..vo.acCfg.boxNums, 16, {anchorCcp=ccp(0.5, 0), fColor=ccc3(255, 255, 255), childNum = 5})    
        self.boxNumLb2 = G_addLb(bannerBkg, boxNumLbPos2, boxNum.."/"..vo.acCfg.boxNums, 16, {anchorCcp=ccp(0.5, 0), fColor=ccc3(255, 255, 255), childNum = 5})  
        if vo and vo.buyed and vo.buyed == true then
            self.boxNumLb:setVisible(false)
            self.boxNumLb2:setVisible(true)
        else
            self.boxNumLb:setVisible(true)
            self.boxNumLb2:setVisible(false)
        end  
    else
        local boxNumLbPos = ccp(G_getW(bannerBkg) - 10, G_getH(bannerBkg) - 220)
        if vo and vo.acCfg and (vo.acCfg.version == 2 or vo.acCfg.version == 3 or vo.acCfg.version >= 4) then
            boxNumLbPos = ccp(G_getW(bannerBkg) - 80, G_getH(bannerBkg) - 225)
        end
        self.boxNumLb = G_addLb(bannerBkg, boxNumLbPos, boxNum.."/"..vo.acCfg.boxNums, G_getLS(22,18), {anchorCcp=ccp(0.5, 0), fColor=ccc3(255, 255, 255), childNum = 5})    
    end

    
    -- 箱子图片
    local boxSpStr = "ac_jntt_v2_box.png"
    local boxSpStr2 = "ac_jntt_v8_box2a.png"
    if vo and vo.acCfg and (vo.acCfg.version == 3) then
        boxSpStr = "ac_jntt_v3_box.png"
    elseif vo and vo.acCfg and (vo.acCfg.version == 4) then
        boxSpStr = "propbox_p6299.png"
    elseif vo and vo.acCfg and (vo.acCfg.version == 5) then
        boxSpStr = "ac_jntt_v5_box.png"
    elseif vo and vo.acCfg and (vo.acCfg.version == 6) then
        boxSpStr = "ac_jntt_v6_box.png"
    elseif vo and vo.acCfg and (vo.acCfg.version == 7) then
        boxSpStr = "ac_jntt_v7_box.png"
    elseif vo and vo.acCfg and ((vo.acCfg.version == 8 or vo.acCfg.version == 9 or vo.acCfg.version >= 10)) then
        if vo.buyed and vo.buyed == true then
            boxSpStr = "ac_jntt_v8_box1a.png"
            boxSpStr2 = "ac_jntt_v8_box2.png"
        else
            boxSpStr = "ac_jntt_v8_box1.png"
            boxSpStr2 = "ac_jntt_v8_box2a.png"
        end
    end
    local function backFun()
        self:updateUI()
    end
    local function showBoxReward()
        acJnttVoApi:showRewardSDialog(self.layerNum+1,backFun)
    end
    self.upgradeBox = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acJnttCzDialog"
        local openDialog=acJnttCzDialog:new()
        local sd = openDialog:init(self.layerNum+1, CCSizeMake(540, 550),self)
        sceneGame:addChild(sd,self.layerNum+1)
    end
    local boxPos = ccp(self.boxNumLb:getPositionX() - G_getW(self.boxNumLb) - 60, self.boxNumLb:getPositionY() + 35)
    if vo and vo.acCfg and (vo.acCfg.version == 2 or vo.acCfg.version == 3 or vo.acCfg.version >= 4) then
        boxPos = ccp(G_getW(bannerBkg) - 80, G_getH(bannerBkg) - 160)
    end
    local boxPos2 = ccp(self.boxNumLb:getPositionX() - G_getW(self.boxNumLb) - 60, self.boxNumLb:getPositionY() + 35)
    if vo and vo.acCfg and (vo.acCfg.version == 8 or vo.acCfg.version == 9 or vo.acCfg.version >= 10) then
        boxPos = ccp(100,G_getH(bannerBkg) - 180)
        boxPos2 = ccp(G_getW(bannerBkg)-160,G_getH(bannerBkg) - 180)
    end
    local boxSp
    local boxSp2
    if vo and vo.acCfg and (vo.acCfg.version == 8 or vo.acCfg.version == 9 or vo.acCfg.version >= 10) then
        boxSp = G_addSp(bannerBkg, boxPos, boxSpStr, {anchorCcp=ccp(0.5, 0.5), childNum = 5, touchNum = 5, callFun = self.upgradeBox, layerNum = self.layerNum})
        boxSp:setOpacity(0)
        boxSp2 = G_addSp(bannerBkg, boxPos2, boxSpStr2, {anchorCcp=ccp(0.5, 0.5), childNum = 5, touchNum = 5, callFun = self.upgradeBox, layerNum = self.layerNum})
        boxSp2:setOpacity(0)
        self.boxSpEff = G_addSp(bannerBkg, ccp(boxSp:getPositionX(), boxSp:getPositionY()), boxSpStr, {anchorCcp=ccp(0.5, 0.5), childNum = 3, scale=1.3})
        self.boxSpEff2 = G_addSp(bannerBkg, ccp(boxSp2:getPositionX(), boxSp2:getPositionY()), boxSpStr2, {anchorCcp=ccp(0.5, 0.5), childNum = 3, scale=1.3})
        G_addSp(bannerBkg,ccp(boxPos.x+70,boxPos.y-20),"ac_jntt_v8_ck.png",{anchorCcp=ccp(0.5,0.5)})
        G_addSp(bannerBkg,ccp(boxPos2.x+90,boxPos2.y-20),"ac_jntt_v8_ck.png",{anchorCcp=ccp(0.5,0.5)})
        G_addSp(bannerBkg,ccp(G_SW/2,boxPos.y),"ac_jntt_v8_jt.png",{anchorCcp=ccp(0.5,0.5)})
        boxSp:setScale(0.9)
        boxSp2:setScale(0.9)
        self.boxSpEff:setScale(0.9)
        self.boxSpEff2:setScale(0.9)
    else
        boxSp = G_addSp(bannerBkg, boxPos, boxSpStr, {anchorCcp=ccp(0.5, 0.5), childNum = 5, touchNum = 5, callFun = showBoxReward, layerNum = self.layerNum})
        boxSp:setOpacity(0)
        self.boxSpEff = G_addSp(bannerBkg, ccp(boxSp:getPositionX(), boxSp:getPositionY()), boxSpStr, {anchorCcp=ccp(0.5, 0.5), childNum = 3, scale=1.3})
    end
   
    -- 箱子后面的光效
    if vo and vo.acCfg and vo.acCfg.version <= 7 then
        local pzFrameName="signTotal_light0.png"
        local flickerSp = CCSprite:createWithSpriteFrameName(pzFrameName)
        local pzArr=CCArray:create()
        for kk=0,9 do
            local nameStr="signTotal_light"..kk..".png"
            local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame1)
        end
        local leftTime = acJnttVoApi:getLeftTime()
        local animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.08)
        local animate=CCAnimate:create(animation)
        flickerSp:setAnchorPoint(ccp(0.5, 0.5))
        flickerSp:setPosition(ccp(boxSp:getPositionX(), boxSp:getPositionY()))
        flickerSp:setScale(1.6)
        bannerBkg:addChild(flickerSp, 2)
        local repeatForever=CCRepeatForever:create(animate)
        flickerSp:runAction(repeatForever)
        if leftTime and leftTime > 0 or boxNum < 1 then
            flickerSp:setOpacity(0)
        end
        self.flickerSp = flickerSp
    end
    

    -- 进度条
    local proBkg = "ac_jntt_proBg.png"
    local pro = "ac_jntt_pro.png"
    if vo and vo.acCfg and (vo.acCfg.version == 2 or vo.acCfg.version == 3) then
        proBkg = "ac_jntt_v2_proBg.png"
        pro = "ac_jntt_v2_pro.png"
    elseif vo and vo.acCfg and (vo.acCfg.version == 4) then
        proBkg = "ac_jntt_v4_proBg.png"
        pro = "ac_jntt_v4_pro.png"
    elseif vo and vo.acCfg and (vo.acCfg.version == 5) then
        proBkg = "ac_jntt_v5_proBg.png"
        pro = "ac_jntt_v5_pro.png"
    elseif vo and vo.acCfg and (vo.acCfg.version == 6) then
        proBkg = "ac_jntt_v4_proBg.png"
        pro = "ac_jntt_v4_pro.png"
    elseif vo and vo.acCfg and (vo.acCfg.version == 7) then
        proBkg = "ac_jntt_v6_proBg.png"
        pro = "ac_jntt_v6_pro.png"
    elseif vo and vo.acCfg and ((vo.acCfg.version == 8 or vo.acCfg.version == 9 or vo.acCfg.version >= 10)) then
        proBkg = "ac_jntt_v8_proBg.png"
        pro = "ac_jntt_v8_pro.png"
    end
    if vo and vo.acCfg and vo.acCfg.version == 1 then
        local bkgSp = G_addScale9Sp(bannerBkg, ccp(G_getW(bannerBkg)/2, G_getH(bannerBkg) - 200), proBkg, CCRect(35,6,1,1), CCSizeMake(G_VisibleSizeWidth - 120 , 13), {anchorCcp=ccp(0.5, 0.5), childNum=1})
        local bkgW=bkgSp:getContentSize().width
        local bkgH=bkgSp:getContentSize().height
    
        local proSp = G_addScale9Sp(bannerBkg, ccp(bkgSp:getPositionX() - bkgW/2, bkgSp:getPositionY()), pro, CCRect(28,5,1,1), CCSizeMake(bkgW, 10), {anchorCcp=ccp(0, 0.5), childNum=2})
        proSp:setScaleX(math.min(1, leftScore/needScore))
        -- self.proLb=G_addLb(bannerBkg, ccp(bkgSp:getPositionX(), bkgSp:getPositionY()), leftScore.."/"..needScore, fontSize, {anchorCcp=ccp(0.5,0.5), childNum=3, fColor=ccc3(179, 97, 79)})
        self.proLb=G_addLb(bannerBkg, ccp(bkgSp:getPositionX(), bkgSp:getPositionY()), leftScore.."/"..needScore, fontSize, {anchorCcp=ccp(0.5,0.5), childNum=3})
        self.timerSpriteLv = proSp
    elseif vo and vo.acCfg and (vo.acCfg.version == 2 or vo.acCfg.version == 3 or vo.acCfg.version == 4 or vo.acCfg.version == 5 or vo.acCfg.version == 6) then
        AddProgramTimer(bannerBkg, ccp(G_SW/2+45, G_getH(bannerBkg) - 180), 121, 122, " ", proBkg, pro, 123, 1.3,1.3,nil,nil, 1)
        self.timerSpriteLv = tolua.cast(bannerBkg:getChildByTag(121), "CCProgressTimer")
        self.timerSpriteLv:setPercentage(math.min(1, boxNum/vo.acCfg.boxNums) * 100)
        --self.timerSpriteLv:setPosition(ccp(G_SW/2+40, G_getH(bannerBkg) - 175))
    -- elseif vo and vo.acCfg and vo.acCfg.version > 5 then
    --     AddProgramTimer(bannerBkg, ccp(G_SW/2+45, G_getH(bannerBkg) - 130), 121, 122, " ", proBkg, pro, 123, 1.3,1.3,nil,nil, 1)
    --     self.timerSpriteLv = tolua.cast(bannerBkg:getChildByTag(121), "CCProgressTimer")
    --     self.timerSpriteLv:setPercentage(math.min(1, boxNum/vo.acCfg.boxNums) * 100)
    elseif vo and vo.acCfg and vo.acCfg.version == 7 then
        AddProgramTimer(bannerBkg, ccp(G_SW/2+60, G_getH(bannerBkg) - 170), 121, 122, " ", proBkg, pro, 123, 1,1.3,nil,nil, 1)
        self.timerSpriteLv = tolua.cast(bannerBkg:getChildByTag(121), "CCProgressTimer")
        self.timerSpriteLv:setPercentage(math.min(1, boxNum/vo.acCfg.boxNums) * 100)
    elseif vo and vo.acCfg and (vo.acCfg.version == 8 or vo.acCfg.version == 9 or vo.acCfg.version >= 10) then
        AddProgramTimer(bannerBkg, ccp(G_SW/2, G_getH(bannerBkg) - 95), 121, 122, " ", proBkg, pro, 123, 1,1.3,nil,nil, 1)
        self.timerSpriteLv = tolua.cast(bannerBkg:getChildByTag(121), "CCProgressTimer")
        self.timerSpriteLv:setPercentage(math.min(1, boxNum/vo.acCfg.boxNums) * 100)
    end

    -- 一行说明
    local descStr
    local descLbPos
    local descLbColor
    local descLbAp 
    local descLbType
    if vo and vo.acCfg and vo.acCfg.version == 1 then
        descStr = getlocal("ac_jntt_lb7")
        descLbPos = ccp(proSp:getPositionX(), bkgSp:getPositionY() + G_getH(bkgSp)/2 + 5)
        descLbColor = G_mainTitleColor
        descLbAp = ccp(0, 0)
        descLbType = "left"
    elseif vo and vo.acCfg and vo.acCfg.version == 2 then
        descStr = getlocal("ac_jntt_lb7")
        descLbPos = ccp(G_SW/2, G_getH(bannerBkg) - 60)
        descLbColor = G_PropertyColor23
        descLbAp = ccp(0.5, 1)
        descLbType = "center"
    elseif vo and vo.acCfg and vo.acCfg.version == 3 then
        descStr = getlocal("ac_jntt_v3_lb7")
        descLbPos = ccp(G_SW/2, G_getH(bannerBkg) - 60)
        descLbColor = G_PropertyColor23
        descLbAp = ccp(0.5, 1)
        descLbType = "center"
    elseif vo and vo.acCfg and vo.acCfg.version == 4 then
        descStr = getlocal("ac_jntt_lb7")
        descLbPos = ccp(G_SW/2, G_getH(bannerBkg) - 60)
        descLbColor = G_PropertyColor23
        descLbAp = ccp(0.5, 1)
        descLbType = "center"
    elseif vo and vo.acCfg and vo.acCfg.version == 5 then
        descStr = getlocal("ac_jntt_lb7")
        descLbPos = ccp(G_SW/2, G_getH(bannerBkg) - 172)
        descLbColor = G_PropertyColor23
        descLbAp = ccp(0, 0)
        descLbType = "left"
    elseif vo and vo.acCfg and vo.acCfg.version == 6 then
        descStr = getlocal("ac_jntt_v6_lb7")
        descLbPos = ccp(G_SW/2, G_getH(bannerBkg) - 172)
        descLbColor = G_PropertyColor23
        descLbAp = ccp(0, 0)
        descLbType = "left"
    elseif vo and vo.acCfg and vo.acCfg.version == 7 then
        descStr = getlocal("ac_jntt_v7_lb7")
        descLbPos = ccp(G_SW/2, G_getH(bannerBkg) - 152)
        descLbColor = ccc3(23, 50, 69)
        descLbAp = ccp(0, 0)
        descLbType = "left"
    elseif vo and vo.acCfg and vo.acCfg.version == 8 then
        descStr = getlocal("ac_jntt_v8_lb7")
        descLbPos = ccp(G_SW/2, G_getH(bannerBkg) - 85)
        descLbColor = ccc3(194, 226, 255)
        descLbAp = ccp(0.5, 0)
        descLbType = "left"
    elseif vo and vo.acCfg and vo.acCfg.version == 9 then
        descStr = getlocal("ac_jntt_v9_lb7")
        descLbPos = ccp(G_SW/2, G_getH(bannerBkg) - 85)
        descLbColor = ccc3(194, 226, 255)
        descLbAp = ccp(0.5, 0)
        descLbType = "left"
    elseif vo and vo.acCfg and vo.acCfg.version >= 10 then
        local acProp = acJnttVoApi:getAcProp()
        descStr = getlocal("ac_jntt_v13_lb7", {acProp.name})
        descLbPos = ccp(G_SW/2, G_getH(bannerBkg) - 85)
        descLbColor = ccc3(194, 226, 255)
        descLbAp = ccp(0.5, 0)
        descLbType = "left"
    end
    -- local descLb = G_addWrapLb(bannerBkg, descLbPos, descStr, fontSize, 400, {anchorCcp=descLbAp, lbType=descLbType, childNum = 3,fColor=descLbColor})
    -- 宝箱领取时间的倒计时
    local timeLbPos
    local timeLbColor
    if vo and vo.acCfg and vo.acCfg.version == 1 then
        timeLbPos = ccp(descLbPos.x, descLbPos.y + 20)
        timeLbColor = ccc3(171,242,123)
    elseif vo and vo.acCfg and (vo.acCfg.version == 2 or vo.acCfg.version == 3 or vo.acCfg.version >= 4) then
        -- timeLbPos = ccp(descLb:getPositionX()-140, 95)
        timeLbPos = ccp(G_SW/2, G_getH(bannerBkg) - 180)
        timeLbColor = G_PropertyColor23
    end
    if vo and vo.acCfg and (vo.acCfg.version == 8 or vo.acCfg.version == 9) then
        timeLbPos = ccp(G_SW/2, G_getH(bannerBkg) - 150)
        timeLbColor = G_PropertyColor23
    end
    self.leftTimeLb = G_addWrapLb(bannerBkg, timeLbPos, " ", fontSize, 200, {anchorCcp=ccp(0, 1), lbType="left", fColor=timeLbColor})

    if vo and vo.acCfg and (vo.acCfg.version == 8 or vo.acCfg.version == 9 or vo.acCfg.version >= 10) then
        self.leftTimeLb:setAnchorPoint(ccp(0.5,0))
    end

    -- 任务数据
    local curDay = acJnttVoApi:getAcDays() -- 当前是活动的第几天
    local days = #vo.acCfg.taskList -- 一共有多少天的任务
    self.tabIndex = math.min(days, curDay) -- 当前是第几天
    self.subTabIndex = 1 -- 默认显示第一组任务

    local cellH = sy - 25 - (G_getH(bannerBkg)/3*2)
    local len=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,25), nil, CCSizeMake(G_SW, cellH), callFun, callFun2, cellH, len, {childNum = 3})

    -- tv底下的半透背景
    if vo and vo.acCfg and vo.acCfg.version == 1 then
        G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 10), "ac_jntt_taskContentBg.png", CCRect(8,7,1,1), CCSizeMake(G_SW - 10, cellH + 20 - (10 + 111 + 10 + 47)), {anchorCcp=ccp(0.5, 0), childNum=2} )
    elseif vo and vo.acCfg and (vo.acCfg.version == 2 or vo.acCfg.version == 3 or vo.acCfg.version >= 4) then
    end

end

function acJnttDialog:tvHandler(cell,idx,cellH)
    local vo = acJnttVoApi:getAcVo()
    local cfg = vo.acCfg
    local curDay = acJnttVoApi:getAcDays() -- 当前是活动的第几天
    local days = #cfg.taskList -- 一共有多少天的任务
    local maxFinishDay = cfg.taskDays -- 任务可以做几天
    local fontSize = G_getLS(20, 18)
    local boxNum = acJnttVoApi:getCurBoxNum() -- 箱子数量

    -- 上边的tab
    local function btnHandler(a,b,tag)
        PlayEffect(audioCfg.mouseClick)
        if curDay < tag then -- 没到时间，还没解锁
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jntt_lb4", {tag}),30)
            do return end
        end
        self.tabIndex = tag
        self.subTabIndex = 1
        self:updateUI()
    end
    local fontSize = G_getLS(20, 16)
    local btnW=590/days - 6
    local btnH=111
    local sx=25
    local tabY = cellH-10
    local tabPosYV2 = 0
    local redPosYV2 = 0
    for k = 1, days do -- tabBtn 
        local btnColor=ccc3(190, 173, 170)
        local btnPic="ac_jntt_dayTabBtn.png"
        if vo and vo.acCfg and vo.acCfg.version == 2 then
            btnPic="ac_jntt_v2_dayTabBtn.png"
            btnColor=ccc3(23, 164, 145)
            tabPosYV2 = 40
            redPosYV2 = 10
        elseif vo and vo.acCfg and vo.acCfg.version == 3 then
            btnPic="ac_jntt_v3_dayTabBtn.png"
            btnColor=ccc3(103,163,187)
            tabPosYV2 = 40
            redPosYV2 = 10
        elseif vo and vo.acCfg and vo.acCfg.version >= 4 and vo.acCfg.version<=7 then
            btnPic="ac_jntt_v4_dayTabBtn.png"
            btnColor=ccc3(103,163,187)
            tabPosYV2 = 40
            redPosYV2 = 10
        elseif vo and vo.acCfg and (vo.acCfg.version == 8 or vo.acCfg.version == 9 or vo.acCfg.version >= 10) then
            btnPic="ac_jntt_v8_dayTabBtn.png"
            btnColor=ccc3(103,163,187)
            tabPosYV2 = 40
            redPosYV2 = 10
        end
        if self.tabIndex==k then
            btnColor=ccc3(179, 97, 79)
            btnPic="ac_jntt_dayTabBtn_down.png"
            if vo and vo.acCfg and vo.acCfg.version == 2 then
                btnPic="ac_jntt_v2_dayTabBtn_down.png"
                btnColor=G_attributeColor
            elseif vo and vo.acCfg and vo.acCfg.version == 3 then
                btnPic="ac_jntt_v3_dayTabBtn_down.png"
                btnColor=G_attributeColor
            elseif vo and vo.acCfg and vo.acCfg.version >= 4 and vo.acCfg.version<=7 then
                btnPic="ac_jntt_v4_dayTabBtn_down.png"
                btnColor=G_attributeColor
            elseif vo and vo.acCfg and (vo.acCfg.version == 8 or vo.acCfg.version == 9 or vo.acCfg.version >= 10) then
                btnPic="ac_jntt_v8_dayTabBtn_Down.png"
                btnColor=G_attributeColor
            end
        end

        local btn = G_addSp(cell, ccp(sx+20+(k-1)*(btnW+6),tabY - tabPosYV2), btnPic, {tag=k,anchorCcp=ccp(0,1), layerNum=self.layerNum, callFun=btnHandler, childNum=5, touchNum = 5})
        if vo.version > 5 then 
            btn:setPositionY(btn:getPositionY()+ 30)
        end
        local btnStr = getlocal("activity_lxxf_day", {k})
        -- G_addLb(btn, ccp(btn:getContentSize().width*0.5, btn:getContentSize().height*0.5), btnStr, fontSize, {anchorCcp=ccp(0.5,0.5), fColor=btnColor})
        G_addWrapLb(btn, ccp(G_getW(btn)/2, G_getH(btn)/2), btnStr, fontSize, G_getW(btn)-10, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum = 3, fColor=btnColor})
        -- 红点
        local redPointIcon = G_addSp(btn, ccp(G_getW(btn) - 15, G_getH(btn)-20-redPosYV2), "NumBg.png", {anchorCcp=ccp(0.5, 0.5), childNum = 1})
        redPointIcon:setScale(0.8)
        redPointIcon:setVisible(acJnttVoApi:checkHasRewardByDay(k))
    end
    -- 下边的tab
    local groups = #acJnttVoApi:getAllTaskCfg()[self.tabIndex]
    local function btnHandler(a,b,tag)
        PlayEffect(audioCfg.mouseClick)
        self.subTabIndex = tag
        self:updateUI()
    end
    local btnW=590/groups - 6
    local subTabY = tabY - btnH - 10
    local btnH1 = 47
    local subTabPosYV2 = 0
    for k = 1, groups do -- tabBtn 
        local btnColor=ccc3(158, 100, 64)
        local btnPic="ac_jntt_subTabBtn.png"
        if vo and vo.acCfg and (vo.acCfg.version == 2 or vo.acCfg.version == 3 or vo.acCfg.version >= 4) then
            btnPic="ac_jntt_v"..vo.acCfg.version.."_subTabBtn.png"
            if  vo.acCfg.version == 6 or vo.acCfg.version == 7 or (vo.acCfg.version == 8 or vo.acCfg.version == 9 or vo.acCfg.version >= 10) then 
                btnPic="ac_jntt_v4_subTabBtn.png"
            end
            btnColor=ccc3(142, 139, 150)
            subTabPosYV2 = 15
            if vo and vo.acCfg and vo.acCfg.version == 3 then
                subTabPosYV2 = 10
                sx = 10
                btnW = 205
            end
            if vo and vo.acCfg and vo.acCfg.version >= 4 then
                subTabPosYV2 = 20
                sx = 0
                btnW = 210
            end
        end
        if self.subTabIndex==k then
            btnColor=G_ColorWhite
            btnPic="ac_jntt_subTabBtn_down.png"
            if vo and vo.acCfg and (vo.acCfg.version == 2 or vo.acCfg.version == 3 or vo.acCfg.version >= 4) then
                btnPic="ac_jntt_v"..vo.acCfg.version.."_subTabBtn_down.png"
                if  vo.acCfg.version == 6 or vo.acCfg.version == 7 or (vo.acCfg.version == 8 or vo.acCfg.version == 9 or vo.acCfg.version >= 10) then 
                    btnPic="ac_jntt_v4_subTabBtn_down.png"
                end
            end
        end
        local btn = G_addSp(cell, ccp(sx+(k-1)*(btnW+6),subTabY - subTabPosYV2), btnPic, {tag=k,anchorCcp=ccp(0,1), layerNum=self.layerNum, callFun=btnHandler, childNum=5, touchNum = 5})
        if vo.version > 5 then 
            btn:setPositionY(btn:getPositionY()+ 30)
        end
        local taskType = acJnttVoApi:getAllTaskCfg()[self.tabIndex][k][1].type
        local btnStr = getlocal("task_titleName_"..self.tabIndex.."_"..k) -- 任务类型名字
        G_addLb(btn, ccp(btn:getContentSize().width*0.5, btn:getContentSize().height*0.5), btnStr, fontSize, {anchorCcp=ccp(0.5,0.5), fColor=btnColor})
        
        -- 红点
        local redPointIcon = G_addSp(btn, ccp(G_getW(btn) - 2, G_getH(btn)-5), "NumBg.png", {anchorCcp=ccp(0.5, 0.5), childNum = 1})
        redPointIcon:setScale(0.8)
        local visible = acJnttVoApi:checkHasRewardByDayAndGroup(self.tabIndex, k)
        redPointIcon:setVisible(visible)
        
    end
    -- 具体的任务内容
    local tvH2 = subTabY - btnH1 - 15
    if vo.version > 5 then 
        tvH2 = tvH2 +30
    end
    local taskInfo = acJnttVoApi:getAllTaskInfo(self.tabIndex, self.subTabIndex)
    local len2 = #taskInfo
    local cellHeight = 140
    if vo and vo.acCfg and (vo.acCfg.version == 3 or vo.acCfg.version == 4) then
        cellHeight = 150
    elseif vo and vo.acCfg and (vo.acCfg.version == 5 or vo.acCfg.version == 6 or vo.acCfg.version == 7 or (vo.acCfg.version == 8 or vo.acCfg.version == 9)) then
        cellHeight = 160
    end
    if vo and vo.acCfg and (vo.acCfg.version == 8 or vo.acCfg.version == 9 or vo.acCfg.version >= 10) then
        tvH2 = tvH2-70
        if vo.acCfg.version >= 10 then
            G_addSp(self.bgLayer,ccp(10,27+tvH2),"ac_jntt_v9_boxdi.png",{anchorCcp = ccp(0,0)})

        else
            G_addSp(self.bgLayer,ccp(10,27+tvH2),"ac_jntt_v"..vo.acCfg.version.."_boxdi.png",{anchorCcp = ccp(0,0)})
        end
        local showBoxReward = function()
            acJnttVoApi:showRewardSDialog(self.layerNum+1,backFun)
			if acJnttVoApi:checkCanGetBoxReward() == false then
                self.lqRedPoint:setVisible(false)
	        end
        end
        if vo and vo.buyed and vo.buyed == true then
            self.boxPic = G_addBtn(self.bgLayer,self.layerNum,ccp(60,55+tvH2),"","ac_jntt_v8_box2.png","ac_jntt_v8_box2.png",showBoxReward,{anchorCcp = ccp(0.5,0.5)})
        else
            self.boxPic = G_addBtn(self.bgLayer,self.layerNum,ccp(60,55+tvH2),"","ac_jntt_v8_box1.png","ac_jntt_v8_box1.png",showBoxReward,{anchorCcp = ccp(0.5,0.5)})
        end
        self.boxPic:setScale(0.6)
        local acProp = acJnttVoApi:getAcProp()
        local pName = acProp.name
        if vo and vo.acCfg.version == 9 then
            pName = getlocal("ac_jntt_v9_item_name_p1")
        end
        boxDesc = getlocal("ac_jntt_box_desc_v13", {pName, vo.acCfg.taskDays+1})
        G_addWrapLb(self.bgLayer,ccp(180,55+tvH2),boxDesc,G_getLS(20,16),250,{anchorCcp=ccp(0,0.5)})
        self.lqBtn,self.lqMenu,self.lqLabel = G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW-50,55+tvH2),getlocal("ac_jntt_cz"),"ac_jntt_v8_lqbtn.png","ac_jntt_v8_lqbtn.png",self.upgradeBox,{anchorCcp=ccp(1,0.5)})
        self.lqLabel:setColor(ccc3(56,45,35))
        self.lqMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
        --新版特效
        self.lqRedPoint = G_addSp(self.bgLayer,ccp(110,G_SH-470),"newNumBg.png",{anchorCcp=ccp(0.5,0.5)})
        if self.flickerSp ~= nil then
            self.flickerSp:removeFromParentAndCleanup(true)
        end
        local flickerSp = CCSprite:createWithSpriteFrameName("bx_00.png")
        local repeatForever1=G_getImageSequenceAnimate("bx_0", 0, 9, 1 / 10, true)
        flickerSp:runAction(repeatForever1)
        local leftTime = acJnttVoApi:getLeftTime()
        flickerSp:setAnchorPoint(ccp(0.5, 0.5))
        flickerSp:setPosition(ccp(60,G_SH-500))
        flickerSp:setScale(0.6)
        if vo and vo.buyed and vo.buyed == true then
            
        else
            self.boxPic:setScale(0.75)
        end
        self.bgLayer:addChild(flickerSp, 5)
        if leftTime and leftTime > 0 or boxNum < 1 then
            flickerSp:setOpacity(0)
            self.lqRedPoint:setVisible(false)
        end
        self.flickerSp = flickerSp
    end
    local function callFun(cell,idx,cellH)
        self:tvHandler2(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv2 = G_addTv(cell, ccp(0, 0), self.layerNum, CCSizeMake(G_VisibleSizeWidth, tvH2-30), callFun, callFun2, cellHeight, len2)
    -- 箱子晃来晃去的动画
    if vo and vo.acCfg and vo.acCfg.version <= 7 then
        if self.boxSpEff and acJnttVoApi:checkGetRewardTime() == true and boxNum > 0 then
            local time = 0.11
            local rotate1 = CCRotateTo:create(time, 15)
            local rotate2 = CCRotateTo:create(time, -15)
            local rotate3 = CCRotateTo:create(time, 10)
            local rotate4 = CCRotateTo:create(time, -10)
            local rotate5 = CCRotateTo:create(time, 0)
            local delay=CCDelayTime:create(1)
            local acArr=CCArray:create()
            acArr:addObject(rotate1)
            acArr:addObject(rotate2)
            acArr:addObject(rotate3)
            acArr:addObject(rotate4)
            acArr:addObject(rotate5)
            acArr:addObject(delay)
            local seq=CCSequence:create(acArr)
            local repeatForever=CCRepeatForever:create(seq)
            self.boxSpEff:runAction(repeatForever)
        elseif self.boxSpEff then
            self.boxSpEff:stopAllActions()
        end
    end
    

    if vo and vo.acCfg and (vo.acCfg.version == 8 or vo.acCfg.version == 9 or vo.acCfg.version >= 10) then
        G_addSp(self.bgLayer,ccp(0,0),"ac_jntt_v8_bottom.png",{anchorCcp = ccp(0,0),childNum=7})
    end

end

function acJnttDialog:tvHandler2(cell,idx,cellH)
    local vo = acJnttVoApi:getAcVo()
    local fontSize = G_getLS(20, 18)
    local taskIndex = idx + 1

    -- 任务数据
    local singleTaskInfo = acJnttVoApi:getAllTaskInfo(self.tabIndex, self.subTabIndex)[taskIndex]
    local taskCfg = singleTaskInfo.cfg
    local taskData = singleTaskInfo.info
    -- 是否在任务期内
    local getOpenBoxTime = acJnttVoApi:checkGetRewardTime()

    -- 任务背景
    local taskBg = "public/newYearImages_2021/ac_jntt_taskBg.jpg"
    if vo and vo.acCfg and vo.acCfg.version == 2 then
        taskBg = "public/acJnttV2/ac_jntt_v2_taskBg.jpg"
    end
    local backSprie
    local taskNameY = 0
    if vo and vo.acCfg and vo.acCfg.version == 2 then
        backSprie = G_addSp_noPlist(cell, taskBg, ccp(13, cellH - 5), {anchorCcp=ccp(0, 1), childNum=1})
    elseif vo and vo.acCfg and vo.acCfg.version == 3 then
        backSprie = G_addSp(cell, ccp(13, cellH - 5), "ac_wyjz_TextBg.png", {anchorCcp=ccp(0, 1), childNum=1})
    elseif vo and vo.acCfg and vo.acCfg.version == 4 then
        backSprie = G_addSp(cell, ccp(13, cellH - 5), "ac_xsnd_v4_taskBg.png", {anchorCcp=ccp(0, 1), childNum=1})
        taskNameY = 5
    elseif vo and vo.acCfg and vo.acCfg.version == 5 then
        backSprie = G_addSp(cell, ccp(G_SW/2, cellH - 5), "ac_frnd21_TextBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
        taskNameY = 5
    elseif vo and vo.acCfg and vo.acCfg.version == 6 then
        backSprie = G_addSp(cell, ccp(G_SW/2, cellH - 5), "ac_xsnd_v6_taskBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
        taskNameY = 5
    elseif vo and vo.acCfg and vo.acCfg.version == 7 then
        backSprie = G_addSp(cell, ccp(G_SW/2, cellH - 5), "ac_xsnd_v6_taskBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
        taskNameY = 5
    elseif vo and vo.acCfg and vo.acCfg.version == 8 then
        backSprie = G_addSp(cell, ccp(G_SW/2, cellH - 5), "ac_jntt_v8_taskBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
        taskNameY = 5
    elseif vo and vo.acCfg and (vo.acCfg.version == 9 or vo.acCfg.version >= 10) then
        backSprie = G_addSp(cell, ccp(G_SW/2, cellH - 5), "ac_jntt_v9_taskBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
        taskNameY = 5
    end

    -- 任务名字
    local taskName = G_getTaskName(taskCfg.type,{FormatNumber(math.min(taskData[1], taskCfg.value)), FormatNumber(taskCfg.value)})
    if taskCfg.type == "sc" then
        taskName = getlocal("activity_chunjiepansheng_sc"..taskCfg.quality.."_title", {FormatNumber(math.min(taskData[1], taskCfg.value)), FormatNumber(taskCfg.value)})
    end
    local taskNameLb = G_addWrapLb(backSprie, ccp(15, G_getH(backSprie) - 15 - taskNameY), taskName, fontSize, G_getW(backSprie) - 10, {anchorCcp=ccp(0, 0.5), lbType="left", childNum = 3})
    if vo and vo.acCfg and (vo.acCfg.version == 8 or vo.acCfg.version == 9 or vo.acCfg.version >= 10) then
        taskNameLb:setPosition(ccp(50, G_getH(backSprie) - 15 - taskNameY))
    end

    -- 任务奖励
    local award = FormatItem(taskCfg.reward, nil, true)
    for j = 1, #award do
        local icon, iconScale = G_getItemIcon(award[j], 80, true, self.layerNum)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(ccp(25 + (j - 1) * 90, 15))
        backSprie:addChild(icon)
        if award[j].type == "p" then
            G_showPropDetail2(award[j].key,icon,nil,nil,self.layerNum,88,-326)
        end
        
        local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20 / iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 5)
        icon:addChild(numLabel, 1)
    end

    -- 按钮
    local taskStatus = acJnttVoApi:getTaskAwardState(self.tabIndex, self.subTabIndex, singleTaskInfo.originIndex)  -- 0 未完成 1 可领取但是没领取 2 完成了
    local btnStr = getlocal("activity_heartOfIron_goto")
    local lbColor = ccc3(150, 24, 30)
    if taskStatus == 1 then -- 可领取且未领取
        lbColor = G_ColorWhite
        btnStr = getlocal("daily_scene_get")
    elseif taskStatus == 2 then --已领取
        btnStr = getlocal("activity_hadReward")
    end
    if taskStatus == 0 and (taskCfg.type == "login" or taskCfg.type == "dl2") then
        btnStr = getlocal("ac_zcrw_btnStr1")
    end

    -- 任务期结束的按钮状态
    if taskStatus == 0 and getOpenBoxTime == true then
        btnStr = getlocal("activity_heartOfIron_over")
    end

    local function listBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        if getOpenBoxTime and taskStatus ~= 1  then -- 到领奖期不能再做任务
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jntt_lb3"),30)
            do return end
        else
            if taskStatus == 0 then
                G_goToDialog(taskCfg.type, self.layerNum + 1, true)
            elseif taskStatus == 1 then
                local function refreshFunc() -- 领任务奖励
                    self:updateUI()
                end
                acJnttVoApi:taskReward(self.tabIndex, self.subTabIndex, singleTaskInfo.originIndex, refreshFunc)
            end
        end
    
    end
    local btnPosX = 510
    local btnPosY = 55
    local btnItem
    local btnPic1,btnDownPic1 = "ac_jntt_btn_goto.png", "ac_jntt_btn_goto_down.png"
    local btnPic2,btnDownPic2 = "ac_jntt_btn_get.png","ac_jntt_btn_get_down.png"
    if vo and vo.acCfg and vo.acCfg.version == 2 then
        lbColor = G_ColorWhite
        btnPic2,btnDownPic2 = "ac_jntt_v2_btn_goto.png", "ac_jntt_v2_btn_goto_down.png"
        btnPic1,btnDownPic1 = "ac_jntt_v2_btn_get.png","ac_jntt_v2_btn_get_down.png"
    elseif vo and vo.acCfg and (vo.acCfg.version == 3 or (vo.acCfg.version >= 4 and vo.acCfg.version <= 7)) then
        lbColor = G_ColorWhite
        btnPic1,btnDownPic1 = "BtnOkSmall.png", "BtnOkSmall_Down.png"
        btnPic2,btnDownPic2 = "BtnRechargeSmall.png","BtnRechargeSmall_Down.png"
    elseif vo and vo.acCfg and (vo.acCfg.version == 8 or vo.acCfg.version == 9 or vo.acCfg.version >= 10) then
        lbColor = G_ColorWhite
        btnPic1,btnDownPic1 = "newUI_btn1.png", "newUI_btn1.png"
        btnPic2,btnDownPic2 = "newUI_btn2.png", "newUI_btn2.png"
    end

    if taskStatus == 0 then
        btnItem = GetButtonItem(btnPic1, btnDownPic1, btnDownPic1, listBtnCallback, nil, " ", G_getLS(22,18))
    else
        btnItem = GetButtonItem(btnPic2, btnDownPic2, btnDownPic2, listBtnCallback, nil, " ", G_getLS(22,18))
    end
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(btnPosX, btnPosY))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    backSprie:addChild(btnMenu)
    
    local btnLabel = GetTTFLabel(btnStr, G_getLS(20, 16))
    btnLabel:setAnchorPoint(ccp(0.5, 0.5))
    btnLabel:setPosition(btnPosX, btnPosY)
    btnLabel:setColor(lbColor)
    backSprie:addChild(btnLabel, 1)
    
    if taskStatus == 2 or (taskStatus == 0 and getOpenBoxTime == true) then -- 已经完成的任务或者任务期结束的时候还没完成的任务
        btnItem:setEnabled(false)
    elseif taskStatus == 0 and (taskCfg.type == "login" or taskCfg.type == "dl2") then
        btnItem:setEnabled(false)
    else
        btnItem:setEnabled(true)
    end
end

function acJnttDialog:hideMainUI()
end

function acJnttDialog:updateUI()
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
    if self.refreshCallFunc then
        self.refreshCallFunc()
    end
    if self:checkCanRefresh() == true then
        local vo = acJnttVoApi:getAcVo()
        local boxNum, needScore, leftScore = acJnttVoApi:getCurBoxNum()
        local leftTime = acJnttVoApi:getLeftTime()

        if leftTime < 1 and boxNum > 0 then
            self.flickerSp:setOpacity(255)
            self.lqRedPoint:setVisible(true)
        else
            self.flickerSp:setOpacity(0)
            self.lqRedPoint:setVisible(false)
        end
        -- 宝箱数量和进度条刷新
        if self.timerSpriteLv then
            if vo and vo.acCfg and vo.acCfg.version == 1 then
                local per = math.min(leftScore/needScore, 1)
                self.timerSpriteLv:setScaleX(per)
            elseif vo and vo.acCfg and (vo.acCfg.version == 2 or vo.acCfg.version == 3 or vo.acCfg.version >= 4) then
                self.timerSpriteLv:setPercentage(math.min(1, boxNum/vo.acCfg.boxNums) * 100)
            end
        end
        if self.boxNumLb then
            self.boxNumLb:setString(boxNum.."/"..vo.acCfg.boxNums)  
        end
        if self.boxNumLb2 then
            self.boxNumLb2:setString(boxNum.."/"..vo.acCfg.boxNums)  
        end

        if self.proLb then
            self.proLb:setString(leftScore.."/"..needScore)
        end

        -- 任务数据
        if self.tv then 
            self.tv:reloadData()
        end
    end
end

-- 刷新数据
function acJnttDialog:refreshData()
    self.initTime = base.serverTime
    local function realSwitchSubTab()
        self:updateUI()
    end
    acJnttVoApi:requestInitData(realSwitchSubTab)
end

function acJnttDialog:tick()
    local vo = acJnttVoApi:getAcVo()
    if acJnttVoApi:isEnd() == true then
        self:close()
        do return end
    end

    -- 跨天刷新
    if self.initTime and G_isToday(self.initTime) == false then
        self:refreshData()
    end

    -- 倒计时刷新
    local leftTime = acJnttVoApi:getLeftTime()
    if self.leftTimeLb and leftTime > 0 then
        local timeStr = getlocal("ac_jntt_lb1", {G_getCountdownTimeStr(leftTime)})
        if vo and vo.acCfg and (vo.acCfg.version == 3 or vo.acCfg.version == 4 or vo.acCfg.version == 5) then
            -- timeStr = getlocal("ac_jntt_v3_lb1", {G_getCountdownTimeStr(leftTime,true)})
            timeStr = G_getCountdownTimeStr(leftTime,true)
        elseif vo and vo.acCfg.version == 6 then 
            timeStr = getlocal("ac_jntt_v6_lb1", {G_getCountdownTimeStr(leftTime)})
        elseif vo and vo.acCfg.version == 7 then 
            timeStr = getlocal("ac_jntt_v7_lb1", {G_getCountdownTimeStr(leftTime)})
        elseif vo and vo.acCfg.version == 8 then 
            timeStr = getlocal("ac_jntt_v8_lb1", {G_getCountdownTimeStr(leftTime)})
        elseif vo and vo.acCfg.version == 9 then 
            timeStr = getlocal("ac_jntt_v9_lb1", {G_getCountdownTimeStr(leftTime)})
        elseif vo and vo.acCfg.version >= 10 then
            local acProp = acJnttVoApi:getAcProp()
            timeStr = getlocal("ac_jntt_v13_lb1", {G_getCountdownTimeStr(leftTime), acProp.name})
        end
        self.leftTimeLb:setString(timeStr)
    end
end

function acJnttDialog:dispose()
    spriteController:removePlist("public/signTotal/signTotalImage.plist")
    spriteController:removeTexture("public/signTotal/signTotalImage.pvr.ccz")
    spriteController:removePlist("public/acJnttV2/acJnttV2.plist")
    spriteController:removeTexture("public/acJnttV2/acJnttV2.pvr.ccz")
    spriteController:removePlist("public/acJnttV2/acJnttV9.plist")
    spriteController:removeTexture("public/acJnttV2/acJnttV9.pvr.ccz")
    spriteController:removeTexture("public/acJnttV2/ac_jntt_v2_BANNER.jpg")
    spriteController:removeTexture("public/acWyjz/ac_frnd21_jntt_Banner.jpg")
    spriteController:removePlist("public/acWyjz/acWyjz.plist")
    spriteController:removeTexture("public/acWyjz/acWyjz.pvr.ccz")
    spriteController:removePlist("public/acWyjz/acWyjz2.plist")
    spriteController:removeTexture("public/acWyjz/acWyjz2.pvr.ccz")
    spriteController:removePlist("public/acWyjz/acWyjz3.plist")
    spriteController:removeTexture("public/acWyjz/acWyjz3.pvr.ccz")
    spriteController:removePlist("public/acWyjz/acWyjz4.plist")
    spriteController:removeTexture("public/acWyjz/acWyjz4.pvr.ccz")
    spriteController:removePlist("public/newYearImages_2021/newYearImages_2021.plist")
    spriteController:removeTexture("public/newYearImages_2021/newYearImages_2021.png")
    spriteController:removePlist("public/acXsndV2/acXsndV2.plist")
    spriteController:removeTexture("public/acXsndV2/acXsndV2.pvr.ccz")
    self.layerNum = nil
    self.bannerHeight = nil
    self.leftTimeLb = nil
    self.boxNumLb = nil
    self.timerSpriteLv = nil
    self.boxSp = nil
    self.tabIndex = nil
    self.subTabIndex = nil
    self.proLb = nil
    self.flickerSp = nil
    self.tv2 = nil
    self.tv = nil
    self.initTime = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
