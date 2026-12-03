acAnniversary5Dialog = commonDialog:new()

function acAnniversary5Dialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    
    self.needSetList = true
    self.timesLbs = {}
    self.chooseSPs = {}
    
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

    spriteController:addPlist("public/acAnniversary5/anniversary5Images.plist")
    spriteController:addTexture("public/acAnniversary5/anniversary5Images.png")
    spriteController:addPlist("public/acAnniversary5/wxtmImages.plist")
    spriteController:addTexture("public/acAnniversary5/wxtmImages.png")

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acAnniversary3.plist")
    spriteController:addPlist("public/acpfzm.plist")
    spriteController:addTexture("public/acpfzm.png")
    spriteController:addPlist("public/acPdd.plist")
    spriteController:addTexture("public/acPdd.png")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    return nc;
end

function acAnniversary5Dialog:initTableView()
    if(self.bgLayer == nil)then
        return
    end
    self.panelLineBg:setVisible(false)
   
    -- 底图
    local bkg = G_addSp_noPlist(self.bgLayer, "public/acWyjz/ac_frnd21_winter_Banner.jpg", ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 80), {anchorCcp=ccp(0.5,1),childNum=1})
    G_addSp_noPlist(self.bgLayer, "public/acWyjz/ac_fq21_bottom.jpg", ccp(G_VisibleSizeWidth*0.5,0), {anchorCcp=ccp(0.5,0),childNum=0})
    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)   
    -- FaceBook分享按钮  begin -----
    local wwyfVo = activityVoApi:getActivityVo("wwyf")
    if (wwyfVo ~= nil and activityVoApi:isStart(wwyfVo) and (G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047")) then
        local function feedClkHandler(tag, object)
            local function sendFeedCallback()
                local function realSwitchSubTab(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.wwyf then
                        local acVo = acWwyfVoApi:getAcVo()
                        acVo:updateSpecialData(sData.data.wwyf)
                        self:updateUI()
                        
                        local rewardTb = sData.data.reward
                        local rdTb = {}
                        for k, v in pairs(rewardTb) do
                            local rd = FormatItem(v)[1]
                            table.insert(rdTb, rd)
                            G_addPlayerAward(rd.type, rd.key, rd.id, tonumber(rd.num), nil, true)
                        end
                        G_showRewardTip(rdTb, true)
                    end
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("shareSuccess"), 30)
                end
                if self.isFeed == 0 then
                    socketHelper:wwyf_fbreward(realSwitchSubTab)
                end
            end
            
            local function feedFun(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data then
                    self.isFeed = sData.data.fb or 0
                    local url = sData.data.url
                    
                    local function goFeed()
                        if G_curPlatName() == "0" then
                            sendFeedCallback()
                        elseif FBSdkHelper ~= nil and url then
                            local title = platFormCfg.feedTitle
                            if type(title) == type(table) then
                                title = title[G_getCurChoseLanguage()]
                            end
                            local content = ""
                            local gameUrl = url
                            local picUrl = serverCfg.feedPicUrl.."feed1.png?tt="..math.random(1, 10000)
                            FBSdkHelper:postFeed(title, content, G_getIsMustHttps(gameUrl), G_getIsMustHttps(picUrl), sendFeedCallback)
                        end
                    end
                    if self.isFeed == 1 then
                        goFeed()
                    else
                        local vo = acWwyfVoApi:getAcVo()
                        local awardStr = ""
                        local atb = FormatItem(vo.fbreward, true, true)
                        for k, v in pairs(atb) do
                            awardStr = awardStr..v.name.." x"..v.num
                            
                            --德语的变态要求
                            if G_getCurChoseLanguage() == "de" then
                                if k == 1 then
                                    awardStr = awardStr..", "
                                elseif k == 2 then
                                    awardStr = awardStr.." und "
                                end
                            else
                                awardStr = awardStr.." "
                            end
                        end
                        local feedStr = getlocal("ac_beerfestival_lab15", {awardStr})
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), goFeed, getlocal("dialog_title_prompt"), feedStr, nil, self.layerNum + 1, nil, nil, nil, getlocal("activity_heartOfIron_goto"), getlocal("cancel"))
                    end
                end
            end
            socketHelper:wwyf_fbURL(feedFun)
        end
        local feedBtn = GetButtonItem6("acAnniversary3_fb.png", feedClkHandler)
        feedBtn:setAnchorPoint(ccp(1, 1))
        local feedMenu = CCMenu:createWithItem(feedBtn)
        feedMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        feedMenu:setPosition(ccp(G_getW(bkg) - 10, G_getH(bkg) - 10))
        bkg:addChild(feedMenu)
    end
    -- FaceBook分享按钮  end -----

    
    -------------------------------------------------------------------
    self.data = {
        {key = "xytz", name = "activity_xytz_title", icon = "ac_ann6_btn_l.png", icon2 = "ac_ann6_xytz.png"}, -- 幸运骰子
        {key = "wxtm", name = "activity_wxtm_title", icon = "ac_ann6_btn_r.png", icon2 = "ac_ann6_lxtm.png"}, -- 五星同盟
        {key = "zzjx2", name = "activity_zzjx2_title_v9", icon = "ac_ann6_btn_l.png", icon2 = "ac_ann6_zzjx.png"}, -- 至臻精选2
        {key = "swsd", name = "ac_swsd_title", icon = "ac_ann6_btn_r.png", icon2 = "ac_ann6_zhsd.png"}, -- 守卫商店
        {key = "sznczfl", name = "ac_sznczfl_title_v4", icon = "ac_ann6_btn_l.png", icon2 = "ac_ann6_czfl.png"}, -- 充值返利
        {key = "activeTask", name = "ac_activeTask_title", icon = "ac_ann6_btn_r.png", icon2 = "ac_ann6_hyrw.png"}, -- 国庆节活动组任务
        {key = "znjy", name = "activity_znjy_title", icon = "ac_ann6_btn_l.png", icon2 = "ac_ann6_znjy.png"}, -- 皮肤专卖
        --{key = "pfzm", name = "activity_pfzm_title_v23", icon = "ac_ann6_btn_l.png", icon2 = "ac_ann6_pfzm.png"}, -- 皮肤专卖
        --{key = "bbw", name = "ac_bbw_title", icon = "ac_ann6_btn_r.png", icon2 = "ac_ann6_bbw.png"},-- 表白屋
        --{key = "wwyf", name = "activity_wwyf_title", icon = "ac_ann6_btn_l.png", icon2 = "ac_ann6_wwyf.png"}, -- 无畏远方
        {key = "tjlb", name = "activity_tjlb_title", icon = "ac_ann6_btn_r.png", icon2 = "ac_ann6_zbx.png"}, -- 无畏远方


    }
    
    -------------------------------------------------------------------
    
    self.contentBeginPosY = bkgH  -  230
    self:initMainContent(bkg)
    self:updateUI()
end

function acAnniversary5Dialog:initMainContent(parent)
    local iconPosTb = {
        ccp(G_getW(parent) * 0.25, self.contentBeginPosY - 200), 
        ccp(G_getW(parent) * 0.75, self.contentBeginPosY - 200), 
        ccp(G_getW(parent) * 0.25, self.contentBeginPosY - 300),
        ccp(G_getW(parent) * 0.75, self.contentBeginPosY - 300),
        ccp(G_getW(parent) * 0.25, self.contentBeginPosY - 400),
        ccp(G_getW(parent) * 0.75, self.contentBeginPosY - 400),
        ccp(G_getW(parent) * 0.25, self.contentBeginPosY - 500),
        ccp(G_getW(parent) * 0.75, self.contentBeginPosY - 500), 
        ccp(G_getW(parent) * 0.25, self.contentBeginPosY - 600),
        ccp(G_getW(parent) * 0.75, self.contentBeginPosY - 600),
    }
    for k, v in pairs(self.data) do
        local cellData = self.data[k]
        local function callback(...)
            PlayEffect(audioCfg.mouseClick)
            local acVo 
            if cellData.key == "wxtm" or cellData.key == "swsd" then
                acVo = activityVoApi:getActivityVo("wxtm")
            else
                acVo = activityVoApi:getActivityVo(cellData.key)
            end
            if acVo and acVo.acCfg then
                if acVo.acCfg.levelLimit and (acVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() < acVo.acCfg.levelLimit) then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("local_war_level_limit", {acVo.acCfg.levelLimit}), 30)
                    do return end
                end
            end
            if cellData.key ~= "tjlb" and (acVo == nil or activityVoApi:isStart(acVo) == false) then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage180"), 28)
                return
            end
            if cellData.key ~= "tjlb" and base.tjlb == 0 then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage180"), 28)
                return
            end
            if cellData.key == "wxtm" then
                acWxtmDialog:showDialog(self.layerNum + 1)
            elseif cellData.key == "xytz" then
                acXytzVoApi:showDialog(self.layerNum + 1)
            elseif cellData.key == "tthq" then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acTthq5Dialog"
                acTthq5Dialog:showDialog(self.layerNum + 1)
            elseif cellData.key == "lshg" then
                acLshgVoApi:showDialog(self.layerNum + 1)
            elseif cellData.key == "sznczfl" then
                acSznczflVoApi:showDialogFullSrc(self.layerNum + 1)
            elseif cellData.key == "wwyf" then
                activityVoApi:showWwyfDialog(self.layerNum + 1)
            elseif cellData.key == "pfzm" and acPfzmVoApi then
                acPfzmVoApi:showDialog(self.layerNum + 1)
            elseif cellData.key == "swsd" then
                acWxtmVoApi:showSwsdDialog(self.layerNum + 1)
            elseif cellData.key == "bbw" and acBbwVoApi then
                acBbwVoApi:showCommonDialog(self.layerNum + 1)
                -- acBbwVoApi:showDialog(5)
            elseif cellData.key == "zzjx2" then
                acZzjx2VoApi:showDialog(self.layerNum + 1)
            elseif cellData.key == "activeTask" then
                acActiveTaskVoApi:showDialog(self.layerNum + 1)
            elseif cellData.key == "znjy" then
                acZnjyVoApi:showDialog(self.layerNum + 1)
            elseif cellData.key == "tjlb" then
                self:close()
                mainUiQuickBtn:showDailyHappy("tjlb")
            end
        end
        local backSprie = LuaCCSprite:createWithSpriteFrameName(cellData.icon, callback)
        backSprie:setPosition(iconPosTb[k])
        backSprie:setAnchorPoint(ccp(0.5, 0.5))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
        parent:addChild(backSprie, 2)
        local offsety = 60
        if math.fmod(k, 2) == 0 then
            offsety = -60
        end
        if math.fmod(k, 2) == 0 then
            G_addSp(backSprie, ccp(backSprie:getContentSize().width - 80, backSprie:getContentSize().height/2), cellData.icon2, {anchorCcp=ccp(0.5,0.5), childNum=4})    
        else
            G_addSp(backSprie, ccp(80, backSprie:getContentSize().height/2), cellData.icon2, {anchorCcp=ccp(0.5,0.5), childNum=4})    
        end
        local titleLb = G_addWrapLb(parent, ccp(backSprie:getPositionX() + offsety, backSprie:getPositionY()), getlocal(cellData.name), G_getLS(20, 18), 150, {anchorCcp=ccp(0.5, 0.5), childNum = 4, lbType="center"})

        -- if cellData.key == "wwyf" and G_is3KwanPlat() then
        --     backSprie:setPositionX(999999)
        --     titleLb:setPositionX(999999)          
        -- end
    end

end

function acAnniversary5Dialog:updateUI()

end

function acAnniversary5Dialog:hideMainUI()

end

function acAnniversary5Dialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    spriteController:removePlist("public/acAnniversary5/anniversary5Images.plist")
    spriteController:removeTexture("public/acAnniversary5/anniversary5Images.png")
    spriteController:removePlist("public/acAnniversary5/wxtmImages.plist")
    spriteController:removeTexture("public/acAnniversary5/wxtmImages.png")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acAnniversary3.plist")
    spriteController:removePlist("public/acpfzm.plist")
    spriteController:removeTexture("public/acpfzm.png")
    spriteController:removePlist("public/acPdd.plist")
    spriteController:removeTexture("public/acPdd.png")
end
