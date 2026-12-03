acWnxpTab1 = {}

function acWnxpTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function acWnxpTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    self.playAcFlag = nil--是否在播放切换动画
    self:initTableView()
    return self.bgLayer
end

function acWnxpTab1:initTableView()
    local vo = acWnxpVoApi:getAcVo()
    local appear
    if vo.appear and vo.appear > 1 then
        appear = vo.appear
        if vo.appear == 4 or vo.appear == 6 or  vo.appear == 7 then
            appear = 3
        end
    end

    self.showTurn = acWnxpVoApi:getCurTurn()--显示第几轮奖励

    local fontSize = G_getLS(20,16)

    local topBgH = 120
    if G_isIphone5() == true or G_isIphoneX() == true then
        topBgH = 150
    end
    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(46, 39, 1, 1),function()end)
    topBg:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    topBg:setAnchorPoint(ccp(0,1))
    topBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, topBgH))
    topBg:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(topBg)
    
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    local timeLabel = GetTTFLabel(getlocal("activity_timeLabel") ..timeStr, G_t26)
    timeLabel:setAnchorPoint(ccp(0.5, 0.5))
    timeLabel:setPosition(ccp(G_VisibleSizeWidth / 2, topBg:getPositionY() - 30))
    self.bgLayer:addChild(timeLabel)
    
    local descStr
    if appear and appear > 1 then
        descStr = getlocal("ac_wnxp_desc_v"..appear)
    else
        descStr = getlocal("ac_wnxp_desc")
    end
    local desTv, desLabel = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-60, topBgH - 70), descStr, 20, kCCTextAlignmentLeft,G_ColorBlue)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(30, topBg:getPositionY() - topBgH+10))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(10)
    
    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local tabStr
        if appear and appear > 1 then
            tabStr = {" ", getlocal("ac_wnxp_info4_v"..appear)," ", getlocal("ac_wnxp_info3_v"..appear)," ", getlocal("ac_wnxp_info2_v"..appear), " ", getlocal("ac_wnxp_info1_v"..appear), " "}
        else
            tabStr = {" ", getlocal("ac_wnxp_info4")," ", getlocal("ac_wnxp_info3")," ", getlocal("ac_wnxp_info2"), " ", getlocal("ac_wnxp_info1"), " "}
        end
        local tabColor = {nil, nil, nil, nil, nil, nil, nil, nil, nil}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 55, timeLabel:getPositionY()))
    self.bgLayer:addChild(menuDesc)
    
    if appear and appear > 1 and appear ~= 5 then
        self.bgPic = "public/acwnxp/acwnxp_bg_v"..appear..".jpg"
    else
        self.bgPic = "public/acwnxp/acwnxp_bg.jpg"
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bg=LuaCCSprite:createWithFileName(self.bgPic,function () end)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setTouchPriority(-(self.layerNum-1)*20-4)
    bg:setAnchorPoint(ccp(0.5,1))
    bg:setPosition(G_VisibleSizeWidth/2,topBg:getPositionY() - topBgH)
    self.bgLayer:addChild(bg)

    self.contentBg = bg
    local resetStr
    if appear and appear > 1 and appear ~= 5 then
        local taskTipLb=GetTTFLabelWrap(getlocal("ac_wnxp_tip_v"..appear,{(vo.acCfg.eachScore[self.showTurn]/vo.acCfg.denominator)*100}),fontSize,CCSizeMake(bg:getContentSize().width - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        taskTipLb:setAnchorPoint(ccp(0,1))
        taskTipLb:setPosition(10,bg:getContentSize().height - 5)
        bg:addChild(taskTipLb)
        if appear ==3 then
            taskTipLb:setColor(ccc3(8, 35, 52))
        else
            taskTipLb:setColor(G_ColorBlue)
        end
        taskTipLb:setTag(8)

        resetStr = getlocal("ac_wnxp_resetTip_v"..appear)
    else
        local key1 = "ac_wnxp_tip"
        local key2 = "ac_wnxp_resetTip"
        if appear == 5 then
            key1 = "ac_wnxp_tip_v5"
            key2 = "ac_wnxp_resetTip_v5"
        end

        local taskTipLb=GetTTFLabelWrap(getlocal(key1,{(vo.acCfg.eachScore[self.showTurn]/vo.acCfg.denominator)*100}),fontSize,CCSizeMake(bg:getContentSize().width - 180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        taskTipLb:setAnchorPoint(ccp(0.5,0.5))
        taskTipLb:setPosition(bg:getContentSize().width*0.5,5+taskTipLb:getContentSize().height * 0.5)
        bg:addChild(taskTipLb)
        taskTipLb:setColor(G_ColorBlue)
        taskTipLb:setTag(8)

        resetStr = getlocal(key2)
    end

    local lineSp = CCSprite:createWithSpriteFrameName("ac_hzdl_title_bkg2.png")
    lineSp:setAnchorPoint(ccp(0.5,0.5))
    lineSp:setScale((G_VisibleSizeWidth-40)/lineSp:getContentSize().width)
    lineSp:setPosition(bg:getContentSize().width*0.5,0)
    bg:addChild(lineSp)

    self.resetLb=GetTTFLabelWrap(resetStr,fontSize,CCSizeMake(G_VisibleSizeWidth - 20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.resetLb:setAnchorPoint(ccp(0.5,0.5))
    self.resetLb:setPosition(G_VisibleSizeWidth*0.5,25+self.resetLb:getContentSize().height * 0.5)
    self.bgLayer:addChild(self.resetLb)
    self.resetLb:setColor(G_ColorBlue)

    local tvY = self.resetLb:getContentSize().height + 45

    self.noLb = GetTTFLabelWrap(getlocal("ac_wnxp_finishedAllTask"),G_t5,CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noLb:setAnchorPoint(ccp(0.5,0.5))
    self.noLb:setPosition(ccp(G_VisibleSizeWidth/2,(bg:getPositionY() - bg:getContentSize().height - lineSp:getContentSize().height * 0.5)*0.5))
    self.bgLayer:addChild(self.noLb)
    self.noLb:setVisible(false)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth-40,bg:getPositionY() - bg:getContentSize().height - tvY - lineSp:getContentSize().height * 0.5), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(20, tvY)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:updateUI()
end

function acWnxpTab1:showProgressContent()
    local contentSp = tolua.cast(self.contentBg:getChildByTag(11),"LuaCCScale9Sprite")
    if contentSp then
        contentSp:removeFromParentAndCleanup(true)
        contentSp = nil
    end
    local contentSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
    contentSp:setAnchorPoint(ccp(0,0))
    contentSp:setContentSize(self.contentBg:getContentSize())
    contentSp:setPosition(ccp(0,0))
    self.contentBg:addChild(contentSp)
    contentSp:setOpacity(0)
    contentSp:setTag(11)
    
    local fontSize = G_getLS(20,18)

    local vo = acWnxpVoApi:getAcVo()

    local appear=vo.appear
    if vo.appear == 4 or vo.appear == 6 or  vo.appear == 7 then
        appear = 3
    end

    local progressValue = 0
    if vo.progress > 0 then
        progressValue = math.floor((vo.progress / vo.acCfg.denominator) * 100)
    end
    local progressLb = GetTTFLabel(getlocal("ac_wnxp_progress",{progressValue > 0 and progressValue.."%%" or progressValue}),fontSize)
    progressLb:setAnchorPoint(ccp(0,0.5))
    progressLb:setPosition(ccp(10,contentSp:getContentSize().height - 15))
    contentSp:addChild(progressLb,15)

    local progressLb2 = GetTTFLabel(getlocal("super_weapon_challenge_troops_schedule",{vo.progress,vo.acCfg.eachScore[self.showTurn]}),fontSize)
    progressLb2:setAnchorPoint(ccp(0,0.5))
    local gap = 0
    if G_getCurChoseLanguage()=="ru" then
        gap = 60
    end
    progressLb2:setPosition(ccp(progressLb:getPositionX() + progressLb:getContentSize().width+gap,progressLb:getPositionY()))
    contentSp:addChild(progressLb2,16)

    if appear == 3 then
        progressLb:setColor(ccc3(8, 35, 52))
        progressLb2:setColor(ccc3(8, 35, 52))
    end
    
    local taskTipLb = tolua.cast(self.contentBg:getChildByTag(8),"CCLabelTTF")
    if appear and appear > 1 and appear ~= 5 then
        if taskTipLb then
            taskTipLb:setString(getlocal("ac_wnxp_tip_v"..appear,{(vo.acCfg.eachScore[self.showTurn]/vo.acCfg.denominator)*100}))
            progressLb:setString(getlocal("ac_wnxp_progress_v"..appear,{progressValue > 0 and progressValue.."%%" or progressValue}))
            progressLb:setPositionY(taskTipLb:getPositionY() - taskTipLb:getContentSize().height - 15)
            progressLb2:setPositionY(progressLb:getPositionY())
        end
        if appear > 2 then
            self:showProgressContent_v3(contentSp)
        else
            self:showProgressContent_v2(contentSp)
        end
        do return end
    end
    if taskTipLb then
        local strKey = "ac_wnxp_tip"
        if appear and appear == 5 then
            strKey = "ac_wnxp_tip_v5"
        end
        taskTipLb:setString(getlocal(strKey,{(vo.acCfg.eachScore[self.showTurn]/vo.acCfg.denominator)*100}))
    end
    local rectStartY = 11
    local posX,posY = 317-28,159.5
    local progressHeight = 182
    local maxIxs=math.min(self.showTurn, 2)
    if vo.progress > 0 then
        local centerBg = CCSprite:createWithSpriteFrameName("acwnxp_light_"..maxIxs..".png")
        centerBg:setAnchorPoint(ccp(0.5,0.5))
        centerBg:setPosition(ccp(contentSp:getContentSize().width * 0.5-8, contentSp:getContentSize().height * 0.5))
        contentSp:addChild(centerBg,1)

        local rectSp = CCSprite:createWithSpriteFrameName("acwnxp_rect_"..maxIxs..".png")
        
        local per
        if self.showTurn > 1 then
            per = math.min(1,(vo.progress-vo.acCfg.eachScore[self.showTurn-1])/(vo.acCfg.eachScore[self.showTurn]-vo.acCfg.eachScore[self.showTurn-1]))
        else
            per = math.min(1,vo.progress/vo.acCfg.eachScore[self.showTurn])
        end
        local clipper=CCClippingNode:create()
        local clipperSize = CCSizeMake(rectSp:getContentSize().width,rectStartY+progressHeight * per)
        clipper:setContentSize(clipperSize)

        rectSp:setAnchorPoint(ccp(0,0))
        rectSp:setPosition(ccp(0,0))
        clipper:addChild(rectSp) --被遮罩

        local stencil=CCDrawNode:getAPolygon(clipperSize,1,1)
        clipper:setStencil(stencil) --遮罩

        clipper:setPosition(ccp(posX-rectSp:getContentSize().width*0.5, posY))
        contentSp:addChild(clipper,2)
        
        if per < 1 then
            local lineSp = CCSprite:createWithSpriteFrameName("acwnxp_line_"..maxIxs..".png")
            lineSp:setAnchorPoint(ccp(0.5,0.5))
            lineSp:setPosition(ccp(posX,posY+clipperSize.height))
            contentSp:addChild(lineSp,12)
            lineSp:setScaleX(2.5)
            lineSp:setScaleY(1.5)
            local blendFunc=ccBlendFunc:new()
            blendFunc.src=GL_SRC_ALPHA
            blendFunc.dst=GL_ONE
            lineSp:setBlendFunc(blendFunc)
            local scaleSmall = CCScaleTo:create(0.7,1.4,0.5)
            local scaleBig = CCScaleTo:create(0.7,2.5,1.5)
            local seq = CCSequence:createWithTwoActions(scaleSmall,scaleBig)
            lineSp:runAction(CCRepeatForever:create(seq))

            local particleS = CCParticleSystemQuad:create("public/acwnxp/acwnxp_lizi_"..maxIxs..".plist")
            particleS:setPositionType(kCCPositionTypeGrouped)
            particleS:setPosition(lineSp:getPositionX(), lineSp:getPositionY())
            contentSp:addChild(particleS,13)
        end
    end

    local function playNextTurnAc3()
        self.playAcFlag = nil
        self:updateUI()
    end

    local function playNextTurnAc2()
        local acSp = CCSprite:createWithSpriteFrameName("acwnxp_ac_1.png")
        acSp:setScale(1.25)
        acSp:setAnchorPoint(ccp(0.5,0.5))
        acSp:setPosition(ccp(285.5, 251.5))
        contentSp:addChild(acSp,4)
        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_SRC_ALPHA
        blendFunc.dst=GL_ONE
        acSp:setBlendFunc(blendFunc)

        local frameArr = CCArray:create()
        for kk = 1, 16 do
            local nameStr = "acwnxp_ac_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            if frame then
                frameArr:addObject(frame)
            end
        end
        local animation = CCAnimation:createWithSpriteFrames(frameArr)
        animation:setDelayPerUnit(0.04)
        acSp:runAction(CCAnimate:create(animation))

        local lineBlue = CCSprite:createWithSpriteFrameName("acwnxp_line_blue.png")
        lineBlue:setAnchorPoint(ccp(0.5,0.5))
        lineBlue:setPosition(ccp(299.5, 322))
        contentSp:addChild(lineBlue,5)
        lineBlue:setScale(1.25)
        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_SRC_ALPHA
        blendFunc.dst=GL_ONE
        lineBlue:setBlendFunc(blendFunc)
        lineBlue:runAction(CCFadeTo:create(0.45,0))
    end


    local function playNextTurnAc()
        if self.playAcFlag == true then
            do return end
        end
        self.playAcFlag = true
        --高光
        local gaoliangSp = CCSprite:createWithSpriteFrameName("acwnxp_gaoliang.png")
        gaoliangSp:setAnchorPoint(ccp(0.5,0.5))
        gaoliangSp:setPosition(ccp(293.5, 263))
        gaoliangSp:setScale(2)
        contentSp:addChild(gaoliangSp,3)
        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_SRC_ALPHA
        blendFunc.dst=GL_ONE
        gaoliangSp:setBlendFunc(blendFunc)

        local seq = CCSequence:createWithTwoActions(CCDelayTime:create(0.1),CCCallFuncN:create(playNextTurnAc2))
        local acSpawn = CCSpawn:createWithTwoActions(CCFadeTo:create(0.3,0),seq)
        gaoliangSp:runAction(acSpawn)


        local lineYellow = CCSprite:createWithSpriteFrameName("acwnxp_line_yellow.png")
        lineYellow:setAnchorPoint(ccp(0.5,0.5))
        lineYellow:setPosition(ccp(295.5, 198.5))
        contentSp:addChild(lineYellow,5)
        lineYellow:setScale(1.25)
        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_SRC_ALPHA
        blendFunc.dst=GL_ONE
        lineYellow:setBlendFunc(blendFunc)
        local acArr = CCArray:create()
        acArr:addObject(CCFadeTo:create(0.65,255))
        acArr:addObject(CCFadeTo:create(0.65,0))
        acArr:addObject(CCCallFunc:create(playNextTurnAc3))
        lineYellow:runAction(CCSequence:create(acArr))
    end
    
    local posTb = {{48.5, 288},{453, 317},{553, 244},{543, 67.5},{49.5, 66}}
    local posTb1 = {{29.5, 224},{423, 245.5},{480, 193},{441, 21},{20.5, 10.5}}
    local iconW = 90
    local function boxClickHandler(object, name, tag)
        local acVo = acWnxpVoApi:getAcVo()
        local hadReward = false--是否已领取奖励
        local canReward = false--是否可领取奖励
        local rewardTb = FormatItem(acVo.acCfg.giftList[self.showTurn][tag].r,nil,true)
        if acVo.proReTb and acVo.proReTb[self.showTurn] and  acVo.proReTb[self.showTurn][tag] and acVo.proReTb[self.showTurn][tag] == 1 then
            hadReward = true
        elseif acVo.progress >= acVo.acCfg.giftList[self.showTurn][tag].scoreNeed then
            canReward = true
        end
        local function getHandler(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data and sData.data.wnxp then
                    acWnxpVoApi:updateData(sData.data.wnxp)
                    if sData.data.wnxp.reward then
                        local reward=FormatItem(sData.data.wnxp.reward)
                        for k,v in pairs(reward) do
                            G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
                        end
                        G_showRewardTip(reward,true)
                    end
                    acWnxpVoApi:daDian("p_"..self.showTurn.."_"..tag,1)
                    if sData.data.wnxp.sget and sData.data.wnxp.sget > 0 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wnxp_task_getSuccessTip",{sData.data.wnxp.sget}),28)
                    end
                    local turn = acWnxpVoApi:getCurTurn()
                    if turn > self.showTurn then
                        playNextTurnAc()
                    else
                        self:updateUI()
                    end
                end
            end
        end
        if acVo.acCfg.giftList[self.showTurn][tag].showBoatskin or acVo.acCfg.giftList[self.showTurn][tag].choose then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acWnxpSelectSD"
            local td=acWnxpSelectSD:new()
            local titleStr = getlocal("ac_wnxp_select_title_v"..appear)
            local btnStr = getlocal("confirm")
            if canReward then
                btnStr = getlocal("daily_scene_get")
            elseif hadReward then
                btnStr = getlocal("activity_hadReward")
            end
            local function callback(selectIndex)
                if canReward == true then
                    --领取奖励
                    socketHelper:wnxp_getReward(2,tag,self.showTurn,selectIndex,getHandler)
                end
            end
            if acVo.acCfg.giftList[self.showTurn][tag].showBoatskin then
                local descStr = getlocal("ac_wnxp_tz_tip1_v"..appear)
                if canReward then
                    descStr = getlocal("ac_wnxp_tz_tip2_v"..appear)
                elseif hadReward then
                    descStr = getlocal("ac_wnxp_tz_tip3_v"..appear)
                end
                td:init(self.layerNum+1,acVo.acCfg.giftList[self.showTurn][tag].showBoatskin,callback,descStr,titleStr,btnStr,"boatSkin")
            else
                local showTable = {}
                local reward=FormatItem(acVo.acCfg.giftList[self.showTurn][tag].r,nil,true)
                for k,v in pairs(reward) do
                    if v and v.index then
                        showTable[v.index] = v
                    end
                end

                if appear == 5 or appear == 8 then
                    td:init(self.layerNum+1,showTable,callback,nil,titleStr,btnStr,"overload")
                else
                    td:init(self.layerNum+1,showTable,callback,nil,titleStr,btnStr,"xp")
                end

            end
        else
            local btnStr=getlocal("ok")
            if hadReward then
                btnStr=getlocal("activity_hadReward")
            elseif canReward then
                btnStr=getlocal("daily_scene_get")
            end
            local function callback()
                if canReward == true then
                    --领取奖励
                    socketHelper:wnxp_getReward(2,tag,self.showTurn,nil,getHandler)
                end
            end
            require "luascript/script/game/scene/gamedialog/rewardSmallDialog"
            local td=rewardSmallDialog:new()
            td:init(getlocal("ac_wnxp_progress_reward"),rewardTb,btnStr,self.layerNum+1,callback)
        end
    end
    for i=1,SizeOfTable(vo.acCfg.giftList[self.showTurn]) do
        local hadReward = false--是否已领取奖励
        local canReward = false--是否可领取奖励
        if vo.proReTb and vo.proReTb[self.showTurn] and vo.proReTb[self.showTurn][i] and vo.proReTb[self.showTurn][i] == 1 then
            hadReward = true
        elseif vo.progress >= vo.acCfg.giftList[self.showTurn][i].scoreNeed then
            canReward = true
        end

        if hadReward or canReward then
            local addSp = CCSprite:createWithSpriteFrameName("acwnxp_pos"..i..".png")
            addSp:setAnchorPoint(ccp(0, 0))
            addSp:setPosition(ccp(posTb1[i][1]-28,posTb1[i][2]))
            contentSp:addChild(addSp,9)
        end
        local boxPic
        if hadReward == true then
            boxPic = "sign_box_"..math.min(i,5).."_1.png"
        else
            boxPic = "sign_box_"..math.min(i,5).."_0.png"
        end
        local boxSp = LuaCCSprite:createWithSpriteFrameName(boxPic, boxClickHandler)
        boxSp:setAnchorPoint(ccp(0.5, 0.5))
        boxSp:setPosition(ccp(posTb[i][1],posTb[i][2]))
        contentSp:addChild(boxSp,10)
        boxSp:setTag(i)
        boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        boxSp:setScale(0.8)

        if canReward == true then
            local time = 0.14
            local rotate1=CCRotateTo:create(time, 30)
            local rotate2=CCRotateTo:create(time, -30)
            local rotate3=CCRotateTo:create(time, 20)
            local rotate4=CCRotateTo:create(time, -20)
            local rotate5=CCRotateTo:create(time, 0)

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
            boxSp:runAction(repeatForever)
        end

        local progressLb = GetTTFLabel(math.floor((vo.acCfg.giftList[self.showTurn][i].scoreNeed / vo.acCfg.denominator) * 100).."%",fontSize)
        progressLb:setAnchorPoint(ccp(0.5,0.5))
        progressLb:setPosition(ccp(boxSp:getPositionX(),boxSp:getPositionY()+iconW*0.5))
        contentSp:addChild(progressLb,11)
    end
end


function acWnxpTab1:showProgressContent_v2(contentSp)
    local vo = acWnxpVoApi:getAcVo()
    local appear=vo.appear
    local fontSize = G_getLS(20,18)

    local bgWidth=contentSp:getContentSize().width
    local bgHeight=contentSp:getContentSize().height

    local shipW,shipH,shipScale = 600,0
    local shipSp = CCSprite:createWithSpriteFrameName("acwnxp_ship.png")
    shipScale = shipW/shipSp:getContentSize().width
    shipSp:setAnchorPoint(ccp(0.5,0.5))
    shipSp:setScale(shipScale)
    shipSp:setPosition(ccp(bgWidth* 0.5, bgHeight*0.5+60))
    contentSp:addChild(shipSp)
    shipH = shipSp:getContentSize().height * shipScale

    local barWidth=499
    local barX,barY=bgWidth*0.5,70

    local barBgStr = "BlackBg.png"
    local barBgSp
    if vo.appear == 8 then
        barX=0
        barY=150
        barBgStr = "ac_wnxp_barBg_v8.png"
        barBgSp = G_addSp(contentSp,ccp(barX,barY),"ac_wnxp_barBg_v8.png",{anchorCcp=ccp(0,0)})
    else
        barBgSp = LuaCCScale9Sprite:createWithSpriteFrameName(barBgStr,CCRect(2,2,2,2),function()end)
        barBgSp:setContentSize(CCSizeMake(barWidth+4,barBgSp:getContentSize().height))
        barBgSp:setPosition(ccp(barX,barY))
        contentSp:addChild(barBgSp)
    end
    
    local len = SizeOfTable(vo.acCfg.giftList[self.showTurn])
    local perSingle = 100 / (len-1)
    local per = 0
    local need,needPre = 0,0
    for i=2,len do
        need = vo.acCfg.giftList[self.showTurn][i].scoreNeed
        needPre = vo.acCfg.giftList[self.showTurn][i-1].scoreNeed
        if vo.progress >= need then
            per = per + perSingle
        else
            per = per +  (perSingle /(need - needPre)) * (vo.progress-needPre)
            break
        end
    end

    local barStr = "sign_barYellow.png"
    if vo.appear == 8 then
        barStr = "ac_wnxp_bar_v8.png"
    end

    AddProgramTimer(contentSp,ccp(barX,barY),11,12,"",barStr,barStr,13,1,1,nil,nil,1)
    
    local timerSpriteLv=tolua.cast(contentSp:getChildByTag(11),"CCProgressTimer")
    timerSpriteLv:setPercentage(per)

    local timerSpriteBg=tolua.cast(contentSp:getChildByTag(13),"CCSprite")
    timerSpriteBg:setVisible(false)
    
    local rectSp,stencil
    if vo.progress > 0 then
        local lightSp = CCSprite:createWithSpriteFrameName("sign_light.png")
        lightSp:setAnchorPoint(ccp(0.5,0.5))
        contentSp:addChild(lightSp,2)
        lightSp:setPosition(barX-barWidth*0.5+barWidth*per*0.01,barY)

        local per2 = 0
        if self.showTurn > 1 then
            per2 = math.min(1,(vo.progress-vo.acCfg.eachScore[self.showTurn-1])/(vo.acCfg.eachScore[self.showTurn]-vo.acCfg.eachScore[self.showTurn-1]))
        else
            per2 = math.min(1,vo.progress/vo.acCfg.eachScore[self.showTurn])
        end
        rectSp = CCSprite:createWithSpriteFrameName("acwnxp_ship_"..self.showTurn..".png")
        rectSp:setScale(shipScale)
        local clipper=CCClippingNode:create()
        if clipperSizeW and clipperSizeW > 0 then
            clipperSizeW = clipperSizeW + 10*shipScale
        end
        local clipperSize = CCSizeMake(10*shipScale+(shipW-10*shipScale*2)*per2,shipH)
        clipper:setContentSize(clipperSize)

        rectSp:setAnchorPoint(ccp(0,0))
        rectSp:setPosition(ccp(0,0))
        clipper:addChild(rectSp) --被遮罩

        stencil=CCDrawNode:getAPolygon(clipperSize,1,1)
        clipper:setStencil(stencil) --遮罩

        clipper:setPosition(ccp(shipSp:getPositionX()-shipW*0.5, shipSp:getPositionY()-shipH*0.5))
        contentSp:addChild(clipper,2)
        
        if per < 1 then
            local lineType = "l"
            if self.showTurn > 1 then
                lineType = "h"
            end

            local lineSp = CCSprite:createWithSpriteFrameName("acwnxp_acline_"..lineType.."_10.png")
            lineSp:setAnchorPoint(ccp(0.5,0.5))
            lineSp:setPosition(ccp(clipper:getPositionX()+clipperSize.width-14,shipSp:getPositionY()-50))
            contentSp:addChild(lineSp,12)
            lineSp:setScale(2)
            local blendFunc=ccBlendFunc:new()
            blendFunc.src=GL_SRC_ALPHA
            blendFunc.dst=GL_ONE
            lineSp:setBlendFunc(blendFunc)
            
            local frameArr = CCArray:create()
            for kk = 1, 10 do
                local nameStr = "acwnxp_acline_"..lineType.."_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    frameArr:addObject(frame)
                end
            end
            local animation = CCAnimation:createWithSpriteFrames(frameArr)
            animation:setDelayPerUnit(0.07)
            lineSp:runAction(CCAnimate:create(animation))
        end
    end
    
    local function playNextTurnAc3()
        self.playAcFlag = nil
        self:updateUI()
    end

    local function playNextTurnAc()
        if self.playAcFlag == true then
            do return end
        end
        self.playAcFlag = true
        if rectSp then
            rectSp:runAction(CCFadeTo:create(0.53,0))
        end
        local acSp = CCSprite:createWithSpriteFrameName("acwnxp_acship_1.png")
        acSp:setAnchorPoint(ccp(0.5,0.5))
        acSp:setScale(shipScale)
        acSp:setPosition(ccp(shipSp:getPositionX(), shipSp:getPositionY()))
        contentSp:addChild(acSp,4)
        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_SRC_ALPHA
        blendFunc.dst=GL_ONE
        acSp:setBlendFunc(blendFunc)

        local frameArr = CCArray:create()
        for kk = 1, 13 do
            local nameStr = "acwnxp_acship_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            if frame then
                frameArr:addObject(frame)
            end
        end
        local animation = CCAnimation:createWithSpriteFrames(frameArr)
        animation:setDelayPerUnit(0.07)
        acSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(animation),CCCallFunc:create(playNextTurnAc3)))
    end

    local function boxClickHandler(object, name, tag)
        local acVo = acWnxpVoApi:getAcVo()
        local hadReward = false--是否已领取奖励
        local canReward = false--是否可领取奖励
        local rewardTb = FormatItem(acVo.acCfg.giftList[self.showTurn][tag].r,nil,true)
        if acVo.proReTb and acVo.proReTb[self.showTurn] and  acVo.proReTb[self.showTurn][tag] and acVo.proReTb[self.showTurn][tag] == 1 then
            hadReward = true
        elseif acVo.progress >= acVo.acCfg.giftList[self.showTurn][tag].scoreNeed then
            canReward = true
        end
        local function getHandler(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data and sData.data.wnxp then
                    acWnxpVoApi:updateData(sData.data.wnxp)
                    if sData.data.wnxp.reward then
                        local reward=FormatItem(sData.data.wnxp.reward)
                        for k,v in pairs(reward) do
                            G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
                        end
                        G_showRewardTip(reward,true)
                    end
                    acWnxpVoApi:daDian("p_"..self.showTurn.."_"..tag,1)
                    if sData.data.wnxp.sget and sData.data.wnxp.sget > 0 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wnxp_task_getSuccessTip_v2",{sData.data.wnxp.sget}),28)
                    end
                    local turn = acWnxpVoApi:getCurTurn()
                    if turn > self.showTurn then
                        playNextTurnAc()
                    else
                        self:updateUI()
                    end
                end
            end
        end
        if acVo.acCfg.giftList[self.showTurn][tag].showBoatskin or acVo.acCfg.giftList[self.showTurn][tag].choose then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acWnxpSelectSD"
            local td=acWnxpSelectSD:new()
            local titleStr = getlocal("ac_wnxp_select_title_v"..appear)
            local btnStr = getlocal("confirm")
            if canReward then
                btnStr = getlocal("daily_scene_get")
            elseif hadReward then
                btnStr = getlocal("activity_hadReward")
            end
            local function callback(selectIndex)
                if canReward == true then
                    --领取奖励
                    socketHelper:wnxp_getReward(2,tag,self.showTurn,selectIndex,getHandler)
                end
            end
            if acVo.acCfg.giftList[self.showTurn][tag].showBoatskin then
                local descStr = getlocal("ac_wnxp_tz_tip1_v"..appear)
                if canReward then
                    descStr = getlocal("ac_wnxp_tz_tip2_v"..appear)
                elseif hadReward then
                    descStr = getlocal("ac_wnxp_tz_tip3_v"..appear)
                end
                td:init(self.layerNum+1,acVo.acCfg.giftList[self.showTurn][tag].showBoatskin,callback,descStr,titleStr,btnStr,"boatSkin")
            else
                local showTable = {}
                local reward=FormatItem(acVo.acCfg.giftList[self.showTurn][tag].r,nil,true)
                for k,v in pairs(reward) do
                    if v and v.index then
                        showTable[v.index] = v
                    end
                end

                td:init(self.layerNum+1,showTable,callback,nil,titleStr,btnStr,"xp")
            end
        else
            local btnStr=getlocal("ok")
            if hadReward then
                btnStr=getlocal("activity_hadReward")
            elseif canReward then
                btnStr=getlocal("daily_scene_get")
            end
            local function callback()
                if canReward == true then
                    --领取奖励
                    socketHelper:wnxp_getReward(2,tag,self.showTurn,nil,getHandler)
                end
            end
            require "luascript/script/game/scene/gamedialog/rewardSmallDialog"
            local td=rewardSmallDialog:new()
            td:init(getlocal("ac_wnxp_progress_reward_v2"),rewardTb,btnStr,self.layerNum+1,callback)
        end
    end

    local spaceW = barWidth / (len-1)
    local px = (bgWidth - barWidth)*0.5
    local py2 = barY + 15

    local py2Pos = {py2,py2,py2,py2,py2}
    if vo.appear == 8 then
        py2Pos = {barY-15,barY-45,barY-60,barY-45,barY-15}
    end
    for i=1,len do
        local giftCfg = vo.acCfg.giftList[self.showTurn][i]
        if giftCfg then
            local hadReward = false--是否已领取奖励
            local canReward = false--是否可领取奖励
            if vo.proReTb and vo.proReTb[self.showTurn] and vo.proReTb[self.showTurn][i] and vo.proReTb[self.showTurn][i] == 1 then
                hadReward = true
            elseif vo.progress >= vo.acCfg.giftList[self.showTurn][i].scoreNeed then
                canReward = true
            end

            local boxPic
            if hadReward == true then
                boxPic = "sign_box_"..math.min(i,6).."_1.png"
            else
                boxPic = "sign_box_"..math.min(i,6).."_0.png"
            end
            local boxSp = LuaCCSprite:createWithSpriteFrameName(boxPic, boxClickHandler)
            boxSp:setAnchorPoint(ccp(0.5, 0.5))
            boxSp:setPosition(ccp(px,py2))
            if vo.appear == 8 then
                boxSp:setPosition(ccp(px,py2Pos[i]))
            end
            contentSp:addChild(boxSp,10)
            boxSp:setTag(i)
            boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
            boxSp:setScale(0.7)

            if canReward == true then
                local pzFrameName="signTotal_light0.png"
                local flickerSp=CCSprite:createWithSpriteFrameName(pzFrameName)
                local pzArr=CCArray:create()
                for kk=0,9 do
                    local nameStr="signTotal_light"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    if frame then
                        pzArr:addObject(frame)
                    end
                end
                local animation=CCAnimation:createWithSpriteFrames(pzArr)
                animation:setDelayPerUnit(0.08)
                local animate=CCAnimate:create(animation)
                flickerSp:setAnchorPoint(ccp(0.5,0.5))
                flickerSp:setPosition(ccp(px+3,py2Pos[i]))
                -- local blendFunc=ccBlendFunc:new()
                -- blendFunc.src=GL_SRC_ALPHA
                -- blendFunc.dst=GL_ONE
                -- flickerSp:setBlendFunc(blendFunc)
                contentSp:addChild(flickerSp,1)
                local repeatForever=CCRepeatForever:create(animate)
                flickerSp:runAction(repeatForever)


                local fadeIn = CCFadeTo:create(0.33,255)
                local fadeOut = CCFadeTo:create(0.33,200)
                local delay = CCDelayTime:create(0.24)
                local fadeArr=CCArray:create()
                fadeArr:addObject(fadeIn)
                fadeArr:addObject(delay)
                fadeArr:addObject(fadeOut)
                local fadeSeq = CCSequence:create(fadeArr)
                boxSp:setOpacity(0)
                boxSp:runAction(CCRepeatForever:create(fadeSeq))
            elseif hadReward == false then
                local showSp = CCSprite:createWithSpriteFrameName("sign_pointIcon.png")
                showSp:setAnchorPoint(ccp(0.5,0))
                showSp:setPosition(ccp(boxSp:getContentSize().width*0.5,boxSp:getContentSize().height*0.5))
                boxSp:addChild(showSp)

                local awardTab = FormatItem(giftCfg.r,nil,true)[1]
                local rewardIcon = G_getItemIcon(awardTab,showSp:getContentSize().width-14)
                rewardIcon:setAnchorPoint(ccp(0.5,1))
                rewardIcon:setPosition(showSp:getContentSize().width*0.5,showSp:getContentSize().height-5)
                showSp:addChild(rewardIcon,-1)


                local flickerSp = CCSprite:createWithSpriteFrameName("signTotal_tubiao0.png")
                flickerSp:setAnchorPoint(ccp(0.5,0.5))
                flickerSp:setPosition(ccp(showSp:getContentSize().width*0.5,showSp:getContentSize().height*0.5+6))
                showSp:addChild(flickerSp)
                flickerSp:setTag(11)
                
                
                local flickerSp2=CCSprite:createWithSpriteFrameName("signTotal_re0.png")
                flickerSp2:setAnchorPoint(ccp(0.5,0.5))
                flickerSp2:setPosition(ccp(showSp:getContentSize().width*0.5,showSp:getContentSize().height*0.5))
                showSp:addChild(flickerSp2)
                flickerSp2:setTag(22)

                showSp:setScale(0.33)
                flickerSp:setOpacity(0)
                flickerSp2:setOpacity(0)

                local function playAc3(spIcon)
                    spIcon:setScale(0.33)
                    local flickerSp = tolua.cast(spIcon:getChildByTag(11),"CCSprite")
                    if flickerSp then
                        flickerSp:setOpacity(0)
                    end
                    local flickerSp2 = tolua.cast(spIcon:getChildByTag(22),"CCSprite")
                    if flickerSp2 then
                        flickerSp2:setOpacity(0)
                    end
                end
                local function playAc2(spIcon)
                    local flickerSp = tolua.cast(spIcon:getChildByTag(11),"CCSprite")
                    if flickerSp then
                        flickerSp:stopAllActions()
                    end
                    local flickerSp2 = tolua.cast(spIcon:getChildByTag(22),"CCSprite")
                    if flickerSp2 then
                        flickerSp2:stopAllActions()
                    end

                    local pzArr=CCArray:create()
                    for kk=0,10 do
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("signTotal_tubiao"..kk..".png")
                        if frame then
                            pzArr:addObject(frame)
                        end
                    end
                    local animation=CCAnimation:createWithSpriteFrames(pzArr)
                    animation:setDelayPerUnit(0.08)


                    local pzArr2=CCArray:create()
                    for kk=0,9 do
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("signTotal_re"..kk..".png")
                        if frame then
                            pzArr2:addObject(frame)
                        end
                    end
                    local animation2=CCAnimation:createWithSpriteFrames(pzArr2)
                    animation2:setDelayPerUnit(0.08)
                    flickerSp:setOpacity(255)
                    flickerSp2:setOpacity(255)
                    flickerSp:runAction(CCAnimate:create(animation))
                    flickerSp2:runAction(CCAnimate:create(animation2))
                end
                local scaleTo1 = CCScaleTo:create(0.25,1.2)
                local delay = CCDelayTime:create(0.5)
                local scaleArr=CCArray:create()
                scaleArr:addObject(scaleTo1)
                scaleArr:addObject(delay)
                local scaleSeq = CCSequence:create(scaleArr)

                local rotate1=CCRotateTo:create(0.25, 11)
                local rotate2 = CCRotateTo:create(0.25,-11)
                local rotate3=CCRotateTo:create(0.25, 0)
                local rotateArr=CCArray:create()
                rotateArr:addObject(rotate1)
                rotateArr:addObject(rotate2)
                rotateArr:addObject(rotate3)
                local rotateSeq = CCSequence:create(rotateArr)
                
                local spawnArr = CCArray:create()
                spawnArr:addObject(scaleSeq)
                spawnArr:addObject(rotateSeq)
                local spawn=CCSpawn:create(spawnArr)
                local seqArr=CCArray:create()
                seqArr:addObject(spawn)
                seqArr:addObject(CCCallFuncN:create(playAc2))
                seqArr:addObject(CCDelayTime:create(1))
                seqArr:addObject(CCCallFuncN:create(playAc3))

                local seq = CCSequence:create(seqArr)
                showSp:runAction(CCRepeatForever:create(seq))
            end

            local progressLb = GetTTFLabel(math.floor((vo.acCfg.giftList[self.showTurn][i].scoreNeed / vo.acCfg.denominator) * 100).."%",fontSize)
            progressLb:setAnchorPoint(ccp(0.5,0.5))
            progressLb:setPosition(ccp(px,barY-40))
            if vo.appear == 8 then
                progressLb:setPosition(ccp(px,py2Pos[i]-60))
            end
            contentSp:addChild(progressLb,11)

            px = px + spaceW
        end
    end
end

function acWnxpTab1:showProgressContent_v3(contentSp)
    local vo = acWnxpVoApi:getAcVo()
    local fontSize = G_getLS(20,18)

    local bgWidth=contentSp:getContentSize().width
    local bgHeight=contentSp:getContentSize().height

    local appear
    if vo.appear and vo.appear > 1 then
        appear = vo.appear
        if vo.appear == 4 or vo.appear == 6 or  vo.appear == 7 then
            appear = 3
        end
    end

    local shipSpStr = "acWnxp_Medal.png"
    if vo.appear and vo.appear >= 4 then
        shipSpStr = "acWnxp_Medal_v"..vo.appear..".png"
    end
    local shipSp = CCSprite:createWithSpriteFrameName(shipSpStr)
    local shipW,shipH,shipScale = shipSp:getContentSize().width,0,1
    shipSp:setAnchorPoint(ccp(0.5,0.5))
    shipSp:setPosition(ccp(bgWidth* 0.5, bgHeight*0.5+50))
    if vo and vo.appear and vo.appear == 8 then
        shipSp:setPosition(ccp(bgWidth* 0.5, bgHeight*0.5+100))
        local shipEff1 = G_addSp(shipSp,ccp(0,0),"ac_wnxp_plane_0.png",{anchorCcp=ccp(0,0)})
        shipEff1:setScale(2)
        local shipAnim = G_getImageSequenceAnimate("ac_wnxp_plane_",0,14,0.1,true)
        shipEff1:runAction(shipAnim)
        G_setBlendFunc(shipEff1, GL_SRC_ALPHA, GL_ONE)

        local shipEff2 = G_addSp(shipSp,ccp(0,0),"ac_wnxp_planeline_0.png",{anchorCcp=ccp(0,0)})
        shipEff2:setScale(2)
        local lineAnim = G_getImageSequenceAnimate("ac_wnxp_planeline_",0,8,0.1)
        local hideFunc = CCCallFunc:create(function ()
            shipEff2:setOpacity(0)
        end)
        local delay = CCDelayTime:create(0.6)
        local showFunc = CCCallFunc:create(function ()
            shipEff2:setOpacity(255)
        end)
        local arr = CCArray:create()
        arr:addObject(lineAnim)
        arr:addObject(hideFunc)
        arr:addObject(delay)
        arr:addObject(showFunc)
        local animSeq = CCSequence:create(arr)

        local lineMove1 = CCMoveBy:create(1,CCPointMake(234,-72))
        local moveCb = CCCallFunc:create(function ()
            shipEff2:setPosition(0,0)
        end)
        local moveSeq = CCSequence:createWithTwoActions(lineMove1,moveCb)

        local arr1 = CCArray:create()
        arr1:addObject(animSeq)
        arr1:addObject(moveSeq)
        local lineEff = CCSpawn:create(arr1)
        local lineRep = CCRepeatForever:create(lineEff)

        shipEff2:runAction(lineRep)
    end
    contentSp:addChild(shipSp)
    shipH = shipSp:getContentSize().height * shipScale

    local barWidth=499
    local barX,barY=bgWidth*0.5,70

    local barBgStr = "BlackBg.png"
    local barBgSp
    if vo.appear == 8 then
        barX=G_SW/2
        barY=150
        barBgStr = "ac_wnxp_barBg_v8.png"
        barBgSp = G_addSp(contentSp,ccp(barX,barY),"ac_wnxp_barBg_v8.png",{anchorCcp=ccp(0.5,0.5)})
    else
        barBgSp = LuaCCScale9Sprite:createWithSpriteFrameName(barBgStr,CCRect(2,2,2,2),function()end)
        barBgSp:setContentSize(CCSizeMake(barWidth+4,barBgSp:getContentSize().height))
        barBgSp:setPosition(ccp(barX,barY))
        contentSp:addChild(barBgSp)
    end
    
    local len = SizeOfTable(vo.acCfg.giftList[self.showTurn])
    local perSingle = 100 / (len-1)
    local per = 0
    local need,needPre = 0,0
    for i=2,len do
        need = vo.acCfg.giftList[self.showTurn][i].scoreNeed
        needPre = vo.acCfg.giftList[self.showTurn][i-1].scoreNeed
        if vo.progress >= need then
            per = per + perSingle
        else
            per = per +  (perSingle /(need - needPre)) * (vo.progress-needPre)
            break
        end
    end

    local barStr = "sign_barYellow.png"
    if vo.appear == 8 then
        barStr = "ac_wnxp_bar_v8.png"
    end

    AddProgramTimer(contentSp,ccp(barX,barY),11,12,"",barStr,barStr,13,1,1,nil,nil,1)
    
    local timerSpriteLv=tolua.cast(contentSp:getChildByTag(11),"CCProgressTimer")
    timerSpriteLv:setPercentage(per)

    local timerSpriteBg=tolua.cast(contentSp:getChildByTag(13),"CCSprite")
    timerSpriteBg:setVisible(false)
    
    
    local rectSp,stencil
    if vo.progress > 0 then
        local lightSp = CCSprite:createWithSpriteFrameName("sign_light.png")
        lightSp:setAnchorPoint(ccp(0.5,0.5))
        contentSp:addChild(lightSp,2)
        lightSp:setPosition(barX-barWidth*0.5+barWidth*per*0.01,barY)

        local per2 = 0
        if self.showTurn > 1 then
            per2 = math.min(1,(vo.progress-vo.acCfg.eachScore[self.showTurn-1])/(vo.acCfg.eachScore[self.showTurn]-vo.acCfg.eachScore[self.showTurn-1]))
        else
            per2 = math.min(1,vo.progress/vo.acCfg.eachScore[self.showTurn])
        end

        local rectSpStr = "acWnxp_Medal_"..self.showTurn..".png"
        if vo.appear and vo.appear >= 4 then
            rectSpStr = "acWnxp_Medal_"..self.showTurn.."_v"..vo.appear..".png"
        end

        rectSp = CCSprite:createWithSpriteFrameName(rectSpStr)
        rectSp:setScale(shipScale)
        local clipper=CCClippingNode:create()
        -- if clipperSizeW and clipperSizeW > 0 then
        --     clipperSizeW = clipperSizeW + 10*shipScale
        -- end
        -- local clipperSize = CCSizeMake(10*shipScale+(shipW-10*shipScale*2)*per2,shipH)
        if clipperSizeH and clipperSizeH > 0 then
            clipperSizeH = clipperSizeH + 10*shipScale
        end
        local clipperSize = CCSizeMake(shipW,10*shipScale+(shipH-10*shipScale*2)*per2)

        clipper:setContentSize(clipperSize)

        rectSp:setAnchorPoint(ccp(0,0))
        rectSp:setPosition(ccp(0,0))
        clipper:addChild(rectSp) --被遮罩

        stencil=CCDrawNode:getAPolygon(clipperSize,1,1)
        clipper:setStencil(stencil) --遮罩

        clipper:setPosition(ccp(shipSp:getPositionX()-shipW*0.5, shipSp:getPositionY()-shipH*0.5))
        contentSp:addChild(clipper,2)
        
        if per > 1 then
            local lineSp = CCSprite:createWithSpriteFrameName("acwnxp_light_v3_1.png")
            lineSp:setAnchorPoint(ccp(0.5,0.5))
            lineSp:setPosition(ccp(shipSp:getPositionX(),clipper:getPositionY()+clipperSize.height))
            contentSp:addChild(lineSp,12)
            local blendFunc=ccBlendFunc:new()
            blendFunc.src=GL_ONE
            blendFunc.dst=GL_ONE
            lineSp:setBlendFunc(blendFunc)
            
            local frameArr = CCArray:create()
            for kk = 1, 10 do
                local nameStr = "acwnxp_light_v3_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    frameArr:addObject(frame)
                end
            end
            local animation = CCAnimation:createWithSpriteFrames(frameArr)
            animation:setDelayPerUnit(0.07)
            local animate=CCAnimate:create(animation)
            local repeatForever=CCRepeatForever:create(animate)
            lineSp:runAction(repeatForever)
        end
    end

    local function playNextTurnAc()
        if self.playAcFlag == true then
            do return end
        end
        self:updateUI()
    end

    local function boxClickHandler(object, name, tag)
        local acVo = acWnxpVoApi:getAcVo()
        local hadReward = false--是否已领取奖励
        local canReward = false--是否可领取奖励
        local rewardTb = FormatItem(acVo.acCfg.giftList[self.showTurn][tag].r,nil,true)
        if acVo.proReTb and acVo.proReTb[self.showTurn] and  acVo.proReTb[self.showTurn][tag] and acVo.proReTb[self.showTurn][tag] == 1 then
            hadReward = true
        elseif acVo.progress >= acVo.acCfg.giftList[self.showTurn][tag].scoreNeed then
            canReward = true
        end
        local function getHandler(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data and sData.data.wnxp then
                    acWnxpVoApi:updateData(sData.data.wnxp)
                    if sData.data.wnxp.reward then
                        local reward=FormatItem(sData.data.wnxp.reward)
                        for k,v in pairs(reward) do
                            G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
                        end
                        G_showRewardTip(reward,true)
                    end
                    acWnxpVoApi:daDian("p_"..self.showTurn.."_"..tag,1)
                    if sData.data.wnxp.sget and sData.data.wnxp.sget > 0 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wnxp_task_getSuccessTip_v2",{sData.data.wnxp.sget}),28)
                    end
                    local turn = acWnxpVoApi:getCurTurn()
                    if turn > self.showTurn then
                        playNextTurnAc()
                    else
                        self:updateUI()
                    end
                end
            end
        end
        if acVo.acCfg.giftList[self.showTurn][tag].showBoatskin or acVo.acCfg.giftList[self.showTurn][tag].choose then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acWnxpSelectSD"
            local td=acWnxpSelectSD:new()
            local titleStr = getlocal("ac_wnxp_select_title_v"..appear)
            local btnStr = getlocal("confirm")
            if canReward then
                btnStr = getlocal("daily_scene_get")
            elseif hadReward then
                btnStr = getlocal("activity_hadReward")
            end
            local function callback(selectIndex)
                if canReward == true then
                    --领取奖励
                    socketHelper:wnxp_getReward(2,tag,self.showTurn,selectIndex,getHandler)
                end
            end
            if acVo.acCfg.giftList[self.showTurn][tag].showBoatskin then
                local descStr = getlocal("ac_wnxp_tz_tip1_v"..appear)
                if canReward then
                    descStr = getlocal("ac_wnxp_tz_tip2_v"..appear)
                elseif hadReward then
                    descStr = getlocal("ac_wnxp_tz_tip3_v"..appear)
                end
                td:init(self.layerNum+1,acVo.acCfg.giftList[self.showTurn][tag].showBoatskin,callback,descStr,titleStr,btnStr,"boatSkin")
            else
                local showTable = {}
                local reward=FormatItem(acVo.acCfg.giftList[self.showTurn][tag].r,nil,true)
                for k,v in pairs(reward) do
                    if v and v.index then
                        showTable[v.index] = v
                    end
                end
                if appear==3 then
                    td:init(self.layerNum+1,showTable,callback,nil,titleStr,btnStr,"badge")
                elseif appear == 8 then
                    td:init(self.layerNum+1,showTable,callback,nil,titleStr,btnStr,"overload")
                else
                    td:init(self.layerNum+1,showTable,callback,nil,titleStr,btnStr,"xp")
                end
            end
        else
            local btnStr=getlocal("ok")
            if hadReward then
                btnStr=getlocal("activity_hadReward")
            elseif canReward then
                btnStr=getlocal("daily_scene_get")
            end
            local function callback()
                if canReward == true then
                    --领取奖励
                    socketHelper:wnxp_getReward(2,tag,self.showTurn,nil,getHandler)
                end
            end
            require "luascript/script/game/scene/gamedialog/rewardSmallDialog"
            local td=rewardSmallDialog:new()
            td:init(getlocal("ac_wnxp_progress_reward_v3"),rewardTb,btnStr,self.layerNum+1,callback)
        end
    end

    local spaceW = barWidth / (len-1)
    local px = (bgWidth - barWidth)*0.5
    local py2 = barY + 15

    local py2Pos = {py2,py2,py2,py2,py2}
    if vo.appear == 8 then
        py2Pos = {barY-15,barY-45,barY-60,barY-45,barY-15}
    end
    
    for i=1,len do
        local giftCfg = vo.acCfg.giftList[self.showTurn][i]
        if giftCfg then
            local hadReward = false--是否已领取奖励
            local canReward = false--是否可领取奖励
            if vo.proReTb and vo.proReTb[self.showTurn] and vo.proReTb[self.showTurn][i] and vo.proReTb[self.showTurn][i] == 1 then
                hadReward = true
            elseif vo.progress >= vo.acCfg.giftList[self.showTurn][i].scoreNeed then
                canReward = true
            end

            local boxPic
            if hadReward == true then
                boxPic = "sign_box_"..math.min(i,6).."_1.png"
            else
                boxPic = "sign_box_"..math.min(i,6).."_0.png"
            end
            local boxSp = LuaCCSprite:createWithSpriteFrameName(boxPic, boxClickHandler)
            boxSp:setAnchorPoint(ccp(0.5, 0.5))
            boxSp:setPosition(ccp(px,py2))
            if vo.appear == 8 then
                boxSp:setPosition(ccp(px,py2Pos[i]))
            end
            contentSp:addChild(boxSp,10)
            boxSp:setTag(i)
            boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
            boxSp:setScale(0.7)

            if canReward == true then
                local pzFrameName="signTotal_light0.png"
                local flickerSp=CCSprite:createWithSpriteFrameName(pzFrameName)
                local pzArr=CCArray:create()
                for kk=0,9 do
                    local nameStr="signTotal_light"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    if frame then
                        pzArr:addObject(frame)
                    end
                end
                local animation=CCAnimation:createWithSpriteFrames(pzArr)
                animation:setDelayPerUnit(0.08)
                local animate=CCAnimate:create(animation)
                flickerSp:setAnchorPoint(ccp(0.5,0.5))
                flickerSp:setPosition(ccp(px+3,py2Pos[i]))
                -- local blendFunc=ccBlendFunc:new()
                -- blendFunc.src=GL_SRC_ALPHA
                -- blendFunc.dst=GL_ONE
                -- flickerSp:setBlendFunc(blendFunc)
                contentSp:addChild(flickerSp,1)
                local repeatForever=CCRepeatForever:create(animate)
                flickerSp:runAction(repeatForever)


                local fadeIn = CCFadeTo:create(0.33,255)
                local fadeOut = CCFadeTo:create(0.33,200)
                local delay = CCDelayTime:create(0.24)
                local fadeArr=CCArray:create()
                fadeArr:addObject(fadeIn)
                fadeArr:addObject(delay)
                fadeArr:addObject(fadeOut)
                local fadeSeq = CCSequence:create(fadeArr)
                boxSp:setOpacity(0)
                boxSp:runAction(CCRepeatForever:create(fadeSeq))
            elseif hadReward == false then
                local showSp = CCSprite:createWithSpriteFrameName("sign_pointIcon.png")
                showSp:setAnchorPoint(ccp(0.5,0))
                showSp:setPosition(ccp(boxSp:getContentSize().width*0.5,boxSp:getContentSize().height*0.5))
                boxSp:addChild(showSp)

                local awardTab = FormatItem(giftCfg.r,nil,true)[1]
                local rewardIcon = G_getItemIcon(awardTab,showSp:getContentSize().width-14)
                rewardIcon:setAnchorPoint(ccp(0.5,1))
                rewardIcon:setPosition(showSp:getContentSize().width*0.5,showSp:getContentSize().height-5)
                showSp:addChild(rewardIcon,-1)


                local flickerSp = CCSprite:createWithSpriteFrameName("signTotal_tubiao0.png")
                flickerSp:setAnchorPoint(ccp(0.5,0.5))
                flickerSp:setPosition(ccp(showSp:getContentSize().width*0.5,showSp:getContentSize().height*0.5+6))
                showSp:addChild(flickerSp)
                flickerSp:setTag(11)
                
                
                local flickerSp2=CCSprite:createWithSpriteFrameName("signTotal_re0.png")
                flickerSp2:setAnchorPoint(ccp(0.5,0.5))
                flickerSp2:setPosition(ccp(showSp:getContentSize().width*0.5,showSp:getContentSize().height*0.5))
                showSp:addChild(flickerSp2)
                flickerSp2:setTag(22)

                showSp:setScale(0.33)
                flickerSp:setOpacity(0)
                flickerSp2:setOpacity(0)

                local function playAc3(spIcon)
                    spIcon:setScale(0.33)
                    local flickerSp = tolua.cast(spIcon:getChildByTag(11),"CCSprite")
                    if flickerSp then
                        flickerSp:setOpacity(0)
                    end
                    local flickerSp2 = tolua.cast(spIcon:getChildByTag(22),"CCSprite")
                    if flickerSp2 then
                        flickerSp2:setOpacity(0)
                    end
                end
                local function playAc2(spIcon)
                    local flickerSp = tolua.cast(spIcon:getChildByTag(11),"CCSprite")
                    if flickerSp then
                        flickerSp:stopAllActions()
                    end
                    local flickerSp2 = tolua.cast(spIcon:getChildByTag(22),"CCSprite")
                    if flickerSp2 then
                        flickerSp2:stopAllActions()
                    end

                    local pzArr=CCArray:create()
                    for kk=0,10 do
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("signTotal_tubiao"..kk..".png")
                        if frame then
                            pzArr:addObject(frame)
                        end
                    end
                    local animation=CCAnimation:createWithSpriteFrames(pzArr)
                    animation:setDelayPerUnit(0.08)


                    local pzArr2=CCArray:create()
                    for kk=0,9 do
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("signTotal_re"..kk..".png")
                        if frame then
                            pzArr2:addObject(frame)
                        end
                    end
                    local animation2=CCAnimation:createWithSpriteFrames(pzArr2)
                    animation2:setDelayPerUnit(0.08)
                    flickerSp:setOpacity(255)
                    flickerSp2:setOpacity(255)
                    flickerSp:runAction(CCAnimate:create(animation))
                    flickerSp2:runAction(CCAnimate:create(animation2))
                end
                local scaleTo1 = CCScaleTo:create(0.25,1.2)
                local delay = CCDelayTime:create(0.5)
                local scaleArr=CCArray:create()
                scaleArr:addObject(scaleTo1)
                scaleArr:addObject(delay)
                local scaleSeq = CCSequence:create(scaleArr)

                local rotate1=CCRotateTo:create(0.25, 11)
                local rotate2 = CCRotateTo:create(0.25,-11)
                local rotate3=CCRotateTo:create(0.25, 0)
                local rotateArr=CCArray:create()
                rotateArr:addObject(rotate1)
                rotateArr:addObject(rotate2)
                rotateArr:addObject(rotate3)
                local rotateSeq = CCSequence:create(rotateArr)
                
                local spawnArr = CCArray:create()
                spawnArr:addObject(scaleSeq)
                spawnArr:addObject(rotateSeq)
                local spawn=CCSpawn:create(spawnArr)
                local seqArr=CCArray:create()
                seqArr:addObject(spawn)
                seqArr:addObject(CCCallFuncN:create(playAc2))
                seqArr:addObject(CCDelayTime:create(1))
                seqArr:addObject(CCCallFuncN:create(playAc3))

                local seq = CCSequence:create(seqArr)
                showSp:runAction(CCRepeatForever:create(seq))
            end

            local progressLb = GetTTFLabel(math.floor((vo.acCfg.giftList[self.showTurn][i].scoreNeed / vo.acCfg.denominator) * 100).."%",fontSize)
            progressLb:setAnchorPoint(ccp(0.5,0.5))
            progressLb:setPosition(ccp(px,barY-40))
            if vo.appear == 8 then
                progressLb:setPosition(ccp(px,py2Pos[i]-60))
            end
            contentSp:addChild(progressLb,11)

            px = px + spaceW
        end
    end
end

function acWnxpTab1:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        if self.showTaskList then
            return SizeOfTable(self.showTaskList)
        end
        return 0
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth-40, G_getLS(100,120))
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        self:initCell(cell,idx)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acWnxpTab1:initCell(cell,idx)
    local vo=acWnxpVoApi:getAcVo()

    local appear
    if vo.appear and vo.appear > 1 then
        appear = vo.appear
        if vo.appear == 4 or vo.appear == 6 or  vo.appear == 7 then
            appear = 3
        end
    end

    if vo and vo.acCfg then
        local info=vo.acCfg.taskList[self.showTaskList[idx+1]]
        local hadReward = false--是否已领取奖励
        local curNum = 0
        if vo.taskTb and vo.taskTb[info.index] then
            local data = vo.taskTb[info.index]
            if data[1] and data[1] > 0 then 
                curNum = data[1]
            end
            if data[2] and data[2] == 1 then
                hadReward = true
            end
        end

        local fontSize = G_getLS(20,18)
        local cellW = G_VisibleSizeWidth-40
        local cellH=G_getLS(100,120)
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(10, 10, 1, 1), function () end)
        backSprie:setContentSize(CCSizeMake(cellW, cellH))
        backSprie:setAnchorPoint(ccp(0.5, 0))
        backSprie:setPosition(G_VisibleSizeWidth*0.5,0)
        cell:addChild(backSprie)
        
        local numLb = GetTTFLabel(getlocal("activity_czzj_tab2_times", {FormatNumber(curNum), FormatNumber(info.num)}), fontSize)
        local leftW = cellW - 140 - numLb:getContentSize().width - 10 - 10
        local taskLb=GetTTFLabel(getlocal("ac_wnxp_task_"..info.type,{FormatNumber(info.num)}),fontSize)
        if taskLb:getContentSize().width > leftW then
            taskLb=GetTTFLabelWrap(getlocal("ac_wnxp_task_"..info.type,{FormatNumber(info.num)}),fontSize,CCSizeMake(leftW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        end
        taskLb:setAnchorPoint(ccp(0, 0))
        taskLb:setPosition(ccp(10, cellH * 0.5 + 5))
        backSprie:addChild(taskLb)
        taskLb:setColor(G_ColorBlue)

        numLb:setAnchorPoint(ccp(0, 0.5))
        backSprie:addChild(numLb)
        numLb:setPosition(ccp(taskLb:getPositionX() + taskLb:getContentSize().width + 5, taskLb:getPositionY()+taskLb:getContentSize().height*0.5))

        local getStr
        if appear and appear > 1 then
            getStr =  getlocal("ac_wnxp_progress_v"..appear,{"+"..info.scoreGet})
        else
            getStr = getlocal("ac_wnxp_progress",{"+"..info.scoreGet})
        end
        local getLb=GetTTFLabelWrap(getStr,fontSize-2,CCSizeMake(cellW - 140 - 10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        getLb:setAnchorPoint(ccp(0,1))
        getLb:setPosition(10,cellH * 0.5 - 5)
        backSprie:addChild(getLb)

        if hadReward == true then
            local finishedLb = GetTTFLabelWrap(getlocal("activity_jinjiezhuangbei_2"),fontSize,CCSizeMake(140,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            finishedLb:setAnchorPoint(ccp(0.5,0.5))
            finishedLb:setPosition(cellW-70,cellH*0.5)
            backSprie:addChild(finishedLb)
            finishedLb:setColor(G_ColorYellow2)
        else
            local function btnFun()
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if curNum >= info.num then
                        --领取奖励
                        local function getHandler(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                if sData.data and sData.data.wnxp then
                                    acWnxpVoApi:updateData(sData.data.wnxp)
                                    if sData.data.wnxp.reward then
                                        local reward=FormatItem(sData.data.wnxp.reward)
                                        for k,v in pairs(reward) do
                                            G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
                                        end
                                        G_showRewardTip(reward,true)
                                    end
                                    acWnxpVoApi:daDian("t_"..info.index,1)
                                    if sData.data.wnxp.sget and sData.data.wnxp.sget > 0 then
                                        local tipStr
                                        if appear and appear > 1 then
                                            tipStr = getlocal("ac_wnxp_task_getSuccessTip_v"..appear,{sData.data.wnxp.sget})
                                        else
                                            tipStr = getlocal("ac_wnxp_task_getSuccessTip",{sData.data.wnxp.sget})
                                        end
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28)
                                    end
                                    self:updateUI()
                                end
                            end
                        end
                        socketHelper:wnxp_getReward(1,info.index,nil,nil,getHandler)
                    else
                        --前往

                        if info.type == "lc" then
                            G_goToDialog("gl",3,true)
                        else
                            G_goToDialog(info.type,3,true)
                        end
                        -- elseif info.type == "mb" then

                        -- elseif info.type == "cj2" then

                        -- elseif info.type == "pp" then

                        -- elseif info.type == "sc" then

                        -- end
                    end
                end
            end
            local btnItem
            if curNum >= info.num then
                btnItem = GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",btnFun,nil,getlocal("daily_scene_get"),fontSize)
            else
                btnItem = GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",btnFun,nil,getlocal("activity_heartOfIron_goto"),fontSize)
            end
            btnItem:setAnchorPoint(ccp(0.5,0.5))
            local btnMenu=CCMenu:createWithItem(btnItem)
            btnMenu:setPosition(cellW - 120,cellH*0.5)
            btnMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:addChild(btnMenu)
        end
        backSprie:setOpacity(0)
        local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("acwnxp_rankLine.png",CCRect(39, 1, 1, 1),function()end)
        lineSp:setContentSize(CCSizeMake(cellW,lineSp:getContentSize().height))
        lineSp:setAnchorPoint(ccp(0.5,0))
        lineSp:setPosition(ccp(G_VisibleSizeWidth*0.5,0))
        cell:addChild(lineSp)
    end
end

function acWnxpTab1:updateUI()
    if self.playAcFlag == true then
        do return end
    end
    local vo = acWnxpVoApi:getAcVo()
    if vo.progress < vo.acCfg.eachScore[SizeOfTable(vo.acCfg.eachScore)] then
        self.showTaskList = {}
        for k,v in pairs(vo.acCfg.taskList) do
            self.showTaskList[k] = v.index
        end
        local function getTaskState(taskIndex)
            if vo.taskTb and vo.taskTb[taskIndex] then
                local data = vo.taskTb[taskIndex]
                if data[2] and data[2] == 1 then
                    return 3--已完成
                end

                if data[1] and data[1] >= vo.acCfg.taskList[taskIndex].num then 
                    return 1--达成
                end
            end
            return 2--未达成
        end
        local function sortFunc(a,b)
            if a and b then
                return getTaskState(a)<getTaskState(b)
            end
        end
        table.sort(self.showTaskList,sortFunc)
        self.noLb:setVisible(false)
        self.resetLb:setVisible(true)
    else
        self.showTaskList = nil
        self.noLb:setVisible(true)
        self.resetLb:setVisible(false)
    end
    self.showTurn = acWnxpVoApi:getCurTurn()--显示第几轮奖励
    if self.tv then
        self.tv:reloadData()
    end
    if self.contentBg then
        self:showProgressContent()
    end
end

function acWnxpTab1:dispose()
    if self.bgPic then
        CCTextureCache:sharedTextureCache():removeTextureForKey(self.bgPic)
        self.bgPic = nil
    end
    self.layerNum = nil
    self.parent = nil
    self.contentBg = nil
    self.showTurn = nil
    self.showTaskList = nil
    self.noLb = nil
    self.resetLb = nil
    self.playAcFlag = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
