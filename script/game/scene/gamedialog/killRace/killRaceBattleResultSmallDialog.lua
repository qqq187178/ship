-- 夺海奇兵战斗结算小面板
killRaceBattleResultSmallDialog=smallDialog:new()

function killRaceBattleResultSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function killRaceBattleResultSmallDialog:init(layerNum,initialData,isVictory,callBack)
	self.isTouch=nil
    self.isUseAmi=true

    -- 标记自己为结算面板
    self.dialogNameStr = "battleResult"

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    -- 需要先计算出结算面板的高度
    -- 底部按钮的容器高度
    local btnBgHeight = 120
    local isShowFeed = false
    -- 底部按钮一排显示4个
    local btnMaxNum = 4
    local iconSize = 100 -- 奖励icon的尺寸
    local topSpaceHeight = 65 -- 顶端给标题预留的高度
    local centerSpaceHeight = 65 -- 中间给道具名称预留的高度
     -- 奖励信息高度 只有k币
    local awardHeight = 0
    if isVictory==true then
        awardHeight = topSpaceHeight + iconSize + 30
    else
        awardHeight = 30
    end
    -- 战损数据上方间隔
    local battleSpaceHeight = 25
    -- 前头文字快递
    local headFontWidth = 200
    -- 一行战斗数据的高度
    local infoCellHeight = 38
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        infoCellHeight = infoCellHeight*2
    end
    -- 文字高度
    local battleDataHeight = battleSpaceHeight+infoCellHeight*3+10

    local size = CCSizeMake(600,400)
    -- 40为面板标题的高度
    size = CCSizeMake(size.width,40+btnBgHeight+awardHeight+battleDataHeight)

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("battle_result_bg.png",CCRect(315, 108, 1, 1),function()end)
    dialogBg:setOpacity(0)
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self.dialogLayer:addChild(self.bgLayer,1)

    -- 参数空，战败
    if isVictory==nil then
        isVictory = false
    end

    -- 公共的特殊化处理
    self:userHandler()

    -- 面板标题
    local isVictoryLabel = GetTTFLabel(getlocal("fight_content_result_win"),30)
    -- 如果是副本失败了，则显示失败
    if isVictory==false then
        isVictoryLabel:setString(getlocal("fight_content_result_defeat"))
    else
        isVictoryLabel:setColor(G_ColorYellowPro)
    end
    isVictoryLabel:setAnchorPoint(ccp(0.5,0.5))
    isVictoryLabel:setPosition(ccp(size.width/2,self.bgSize.height-25))
    self.bgLayer:addChild(isVictoryLabel,1)

    -- 关闭通用逻辑
    local function commondCloseFunc(isRemove)
        if callBack then
             callBack()
        end
        self:realClose()
        if isRemove==true then
        end
    end

    -- 所有操作的方法
    local function operateHandler(object,name,tag)
        if G_checkClickEnable()==false then
            do return end
        end
        -- 跳转的层级
        local dlayerNum=20
        if tag==99 then
            --"修理舰队"
            require "luascript/script/game/scene/gamedialog/warDialog/tankDefenseDialog"
            local td=tankDefenseDialog:new(dlayerNum,true)
            local tbArr={getlocal("fleetCard"),getlocal("dispatchCard"),getlocal("repair")}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("fleetInfoTitle2"),true,dlayerNum)
            td:tabClick(2)
            sceneGame:addChild(dialog,dlayerNum)
        else
            local function closeAllDialog()
                G_closeAllCommonDialog()
            end
            local classIdx = tag-100
            playerVoApi:showPowerGuideDialog(dlayerNum,classIdx,closeAllDialog)
        end
        commondCloseFunc(tag==99)
    end

    -- 显示战损信息
    local function showBattleDataInfoHandler()
            
        -- 当前大段位
        local grade = initialData.killRace.grade
        -- 当前小段位
        local queue = initialData.killRace.queue
        -- 战损率
        local lossPercent = (initialData.killRace.lossPer/10).."%"
        -- 旧积分
        local totalPoint = initialData.killRace.point
        -- 添加积分
        local addPoint = initialData.killRace.addPoint

        -- 容器
        local infoBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),function()end)
        infoBgSp:setContentSize(CCSizeMake(self.bgSize.width,battleDataHeight))
        infoBgSp:setPosition(ccp(self.bgSize.width/2,btnBgHeight+awardHeight+battleDataHeight/2))
        infoBgSp:setOpacity(0)
        self.bgLayer:addChild(infoBgSp,1)  
        
        -- 起始y坐标
        local infoPosY = battleDataHeight-battleSpaceHeight-infoCellHeight/2

        -- 一行战斗数据的宽度
        local infoCellWidth = self.bgSize.width-140
        -- 文字大小
        local fontSize = 25
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            fontSize = 23
        end

        -- 段位背景
        local gradeBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,10,10),function()end)
        gradeBgSp:setContentSize(CCSizeMake(infoCellWidth,infoCellHeight))
        gradeBgSp:setOpacity(0)
        gradeBgSp:setPosition(ccp(self.bgSize.width/2,infoPosY))
        infoBgSp:addChild(gradeBgSp,1)
        -- 当前段位文字
        local nowGradeFontLb = GetTTFLabelWrap(getlocal("killRace_rank_now_grade").."："..killRaceVoApi:getGradeName(grade,queue),fontSize,CCSizeMake(infoCellWidth-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nowGradeFontLb:setAnchorPoint(ccp(0,0.5))
        nowGradeFontLb:setPosition(ccp(0,gradeBgSp:getContentSize().height/2))
        gradeBgSp:addChild(nowGradeFontLb,1)

        -- 分割线
        local lineSp1 = CCSprite:createWithSpriteFrameName("new_result_line.png")
        lineSp1:setScaleX((infoCellWidth+25)/lineSp1:getContentSize().width)
        lineSp1:setScaleY(3/lineSp1:getContentSize().height)
        lineSp1:setPosition(ccp(infoCellWidth/2,0))
        gradeBgSp:addChild(lineSp1,1)

        -- y坐标变小
        infoPosY = infoPosY - infoCellHeight

        -- 战损率背景
        local damageRateBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,10,10),function()end)
        damageRateBgSp:setContentSize(CCSizeMake(infoCellWidth,infoCellHeight))
        damageRateBgSp:setOpacity(0)
        damageRateBgSp:setPosition(ccp(self.bgSize.width/2,infoPosY))
        infoBgSp:addChild(damageRateBgSp,1)
        -- 战损率
        local damageRateFontLb = GetTTFLabelWrap(getlocal("killRace_rank_kill_per").."："..lossPercent,fontSize,CCSizeMake(infoCellWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        damageRateFontLb:setAnchorPoint(ccp(0,0.5))
        damageRateFontLb:setPosition(ccp(0,damageRateBgSp:getContentSize().height/2))
        damageRateBgSp:addChild(damageRateFontLb,1)

        -- 分割线
        local lineSp2 = CCSprite:createWithSpriteFrameName("new_result_line.png")
        lineSp2:setScaleX((infoCellWidth+25)/lineSp2:getContentSize().width)
        lineSp2:setScaleY(3/lineSp2:getContentSize().height)
        lineSp2:setPosition(ccp(infoCellWidth/2,0))
        damageRateBgSp:addChild(lineSp2,1)

        -- y坐标变小
        infoPosY = infoPosY - infoCellHeight

        -- 积分值背景
        local totalHurtBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,10,10),function()end)
        totalHurtBgSp:setContentSize(CCSizeMake(infoCellWidth,infoCellHeight))
        totalHurtBgSp:setOpacity(0)
        totalHurtBgSp:setPosition(ccp(self.bgSize.width/2,infoPosY))
        infoBgSp:addChild(totalHurtBgSp,1)
        -- 积分
        local totalHurtFontLb = GetTTFLabelWrap(getlocal("serverwar_get_point"),fontSize,CCSizeMake(133,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        totalHurtFontLb:setAnchorPoint(ccp(0,0.5))
        totalHurtFontLb:setPosition(ccp(0,totalHurtBgSp:getContentSize().height/2))
        totalHurtBgSp:addChild(totalHurtFontLb,1)
        -- 总伤害值
        local totalHurtLb = GetTTFLabel("+"..addPoint,fontSize+2)
        totalHurtLb:setAnchorPoint(ccp(0,0.5))
        totalHurtLb:setPosition(ccp(totalHurtFontLb:getContentSize().width,totalHurtBgSp:getContentSize().height/2))
        totalHurtLb:setColor(G_ColorYellow2)
        totalHurtBgSp:addChild(totalHurtLb,2)
    end

    -- 战斗胜负的标志精灵
    local battleFlagSp = nil
    -- 显示奖励信息
    local function showRewardInfoHandler()

        local kCoinNum = initialData.killRace.kcoin

        local rewardBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),function()end)
        rewardBgSp:setContentSize(CCSizeMake(self.bgSize.width,awardHeight))
        rewardBgSp:setPosition(ccp(self.bgSize.width/2,btnBgHeight+rewardBgSp:getContentSize().height/2))
        rewardBgSp:setOpacity(0)
        self.bgLayer:addChild(rewardBgSp,1)

        local lineSp = CCSprite:createWithSpriteFrameName("battle_result_line.png")
        lineSp:setScaleX((self.bgSize.width-50)/lineSp:getContentSize().width)
        lineSp:setScaleY(20/lineSp:getContentSize().height)
        lineSp:setPosition(ccp(self.bgSize.width/2,rewardBgSp:getContentSize().height))
        rewardBgSp:addChild(lineSp,3)

        local titleBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_result_title_bg.png",CCRect(99,16,2,2),function()end)
        titleBgSp:setContentSize(CCSizeMake(self.bgSize.width-100,topSpaceHeight-25))
        titleBgSp:setPosition(ccp(self.bgSize.width/2,rewardBgSp:getContentSize().height-titleBgSp:getContentSize().height/2))
        rewardBgSp:addChild(titleBgSp,1)

        local titleStr = getlocal("huode")..getlocal("award")
        local titleSize = 25
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            titleSize = 22
        end
        local titleLb = GetTTFLabelWrap(titleStr,titleSize,CCSizeMake(titleBgSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        titleLb:setPosition(getCenterPoint(titleBgSp))
        titleLb:setColor(G_ColorYellowPro)
        titleBgSp:addChild(titleLb,1)

        -- 显示k币图标
        local kCoinSp = CCSprite:createWithSpriteFrameName("killRace_k_coin.png")
        kCoinSp:setAnchorPoint(ccp(0.5,0.5))
        kCoinSp:setPosition(ccp(70+kCoinSp:getContentSize().width/2,rewardBgSp:getContentSize().height/2-10))
        kCoinSp:setScale(0.9)
        rewardBgSp:addChild(kCoinSp,2)
        -- -- 背景
        -- local kCoinBgSp = CCSprite:createWithSpriteFrameName("blueBg.png")
        -- kCoinBgSp:setAnchorPoint(ccp(0.5,0.5))
        -- kCoinBgSp:setPosition(ccp(kCoinSp:getPositionX(),kCoinSp:getPositionY()))
        -- kCoinBgSp:setScale(0.9)
        -- rewardBgSp:addChild(kCoinBgSp,1)

        -- local nameLable = GetTTFLabelWrap(getlocal("killRace_k_coin_name"),titleSize,CCSize(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        -- nameLable:setAnchorPoint(ccp(0,1))
        -- nameLable:setPosition(ccp(kCoinSp:getPositionX()+kCoinSp:getContentSize().width/2+10,kCoinSp:getPositionY()+kCoinSp:getContentSize().height/2))
        -- rewardBgSp:addChild(nameLable,2)

        -- 数量
        if kCoinNum and tonumber(kCoinNum)>0 then
            local numLable = GetTTFLabelWrap("x"..kCoinNum,titleSize,CCSize(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            numLable:setAnchorPoint(ccp(0,0.5))
            numLable:setPosition(ccp(kCoinSp:getPositionX()+kCoinSp:getContentSize().width/2,kCoinSp:getPositionY()))
            rewardBgSp:addChild(numLable,2)
        end
    end

    local function showBottomBtnFunc()

        local funcBtnTb = {}

        -- 关闭
        local function closeHandler()
            PlayEffect(audioCfg.mouseClick)
            self.bgLayer:setVisible(false)
            local flag=checkPointVoApi:getRefreshFlag()
            if flag==0 and G_WeakTb.checkPoint then
                G_WeakTb.checkPoint:refresh()
            end
            commondCloseFunc(true)
        end
        local closeVo = {}
        closeVo.type = "close"
        closeVo.showIdx = 4
        closeVo.picNormal = "BtnOkSmall.png"
        closeVo.picDown = "BtnOkSmall_Down.png"
        closeVo.showStr = getlocal("fight_close")
        closeVo.handler = closeHandler
        table.insert(funcBtnTb,closeVo)

        -- 新手引导不可以重播
        if newGuidMgr and newGuidMgr:isNewGuiding()==true then
        -- 触发引导不可以重播
        elseif otherGuideMgr and otherGuideMgr.isGuiding==true then
        else
            -- 回放录像
            local function replayBattleHandler()
                battleScene:close()
                -- 重新播放
                if initialData then
                    initialData.isReplay = true
                    battleScene:initData(initialData)
                end
            end
            local replayVo = {}
            replayVo.type = "replay"
            replayVo.showIdx = 1
            replayVo.picNormal = "BtnOkSmall.png"
            replayVo.picDown = "BtnOkSmall_Down.png"
            replayVo.showStr = getlocal("new_result_replay")
            replayVo.handler = replayBattleHandler
            table.insert(funcBtnTb,replayVo)
        end

        -- 按钮排序 从小到大 
        local function sortAsc(a,b)
            return a.showIdx < b.showIdx
        end
        table.sort(funcBtnTb,sortAsc)

        local btnBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),function()end)
        btnBgSp:setContentSize(CCSizeMake(self.bgSize.width,btnBgHeight))
        btnBgSp:setPosition(ccp(self.bgSize.width/2,btnBgSp:getContentSize().height/2))
        btnBgSp:setOpacity(0)
        self.bgLayer:addChild(btnBgSp,1)

        -- 按钮总数量
        local btnNum = SizeOfTable(funcBtnTb)
        local btnPosX = G_getIconSequencePosx(2,self.bgSize.width/btnNum,self.bgSize.width/2,btnNum)
        local btnMenu = CCMenu:create()
        local btnItem
        local btnFontSize = 26
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            btnFontSize = 23
        end
        for k,v in pairs(funcBtnTb) do
            btnItem = GetButtonItem(v.picNormal,v.picDown,v.picDown,v.handler,nil,v.showStr,btnFontSize)
            btnItem:setScale(1-btnNum*0.05)
            btnItem:setPosition(ccp(btnPosX[k],55))
            btnMenu:addChild(btnItem)

            if v.type=="feed" and isShowFeed==true then
                local feedFontSize = 20
                if platCfg.platCfgBMImage[G_curPlatName()]~=nil then
                    feedFontSize=18
                end
                local feedDescLable = GetTTFLabelWrap(getlocal("feedDesc"),feedFontSize,CCSizeMake(feedFontSize*20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                feedDescLable:setAnchorPoint(ccp(0.5,0))
                feedDescLable:setPosition(ccp(self.bgSize.width/2,btnItem:getPositionY()+btnItem:getContentSize().height/2*(1-btnNum*0.05)+5))
                btnBgSp:addChild(feedDescLable,1)
            end
        end
        btnMenu:setPosition(ccp(0,0))
        btnMenu:setTouchPriority(-(layerNum-1)*20-4)
        btnBgSp:addChild(btnMenu,1)
    end

    -- 显示战斗数据
    showBattleDataInfoHandler()
    if isVictory==true then
        -- 显示奖励信息
        showRewardInfoHandler()
    end
    -- 显示底部按钮
    showBottomBtnFunc()

    local logoPicName = "battle_result_sign_lose.png"
    local logoPosY = self.bgSize.height+10
    if isVictory==true then
        logoPicName = "battle_result_sign_victory.png"
    end
    battleFlagSp = CCSprite:createWithSpriteFrameName(logoPicName)
    if battleFlagSp then
        battleFlagSp:setPosition(ccp(self.bgSize.width/2,logoPosY+battleFlagSp:getContentSize().height/2))
        self.bgLayer:addChild(battleFlagSp,2)
    end

    if self.isUseAmi then
        self:show()
    end

    if isVictory==true then
        local bgUpLightSp = CCSprite:createWithSpriteFrameName("battle_result_bg_light.png")
        bgUpLightSp:setAnchorPoint(ccp(0.5,0.5))
        bgUpLightSp:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-30+170))
        bgUpLightSp:setScale(2.4)
        dialogBg:addChild(bgUpLightSp,-1)
        local acRotate = CCRotateBy:create(10,360)
        local repeatForever = CCRepeatForever:create(acRotate)
        bgUpLightSp:runAction(repeatForever)
    end

    if battleFlagSp~=nil then
        battleFlagSp:setScale(1)
    end
    --星星动画
    local function showStarAniFunc()
    end

    local function showFlagAniFunc()
        local function playFlagMusicFunc()
            PlayEffect(audioCfg.battle_flag_down)
        end
        local flagScale = CCScaleTo:create(0.2,1)
        local flagFadeIn = CCFadeIn:create(0.1)
        local flagArr = CCArray:create()
        flagArr:addObject(flagFadeIn)
        flagArr:addObject(flagScale)
        local musicCallBack = CCCallFunc:create(playFlagMusicFunc)
        local flagSpwan = CCSpawn:create(flagArr)
        local delayTime = CCDelayTime:create(0.1)
        local showStarCallBack = CCCallFunc:create(showStarAniFunc)
        local acArr = CCArray:create()
        acArr:addObject(musicCallBack)
        acArr:addObject(delayTime)
        acArr:addObject(showStarCallBack)
        local seq = CCSequence:create(acArr)
        if battleFlagSp~=nil then
            battleFlagSp:runAction(seq)
        end
    end

    local function playBgMusicFunc()
        SimpleAudioEngine:sharedEngine():stopBackgroundMusic(true)
        if isVictory==true then
            PlayEffect(audioCfg.battle_win)
        else
            PlayEffect(audioCfg.battle_lose)
        end
    end
    local bgMusicCall = CCCallFunc:create(playBgMusicFunc)
    local bgFadeIn = CCFadeTo:create(0.5,220)
    local showFlagCallBack = CCCallFunc:create(showFlagAniFunc)
    local bgAcArr = CCArray:create()
    bgAcArr:addObject(bgMusicCall)
    bgAcArr:addObject(bgFadeIn)
    bgAcArr:addObject(showFlagCallBack)
    local seq = CCSequence:create(bgAcArr)
    dialogBg:runAction(seq)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local waitLayer=CCSprite:create("scene/battle_result_background.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    waitLayer:setOpacity(0)
    waitLayer:setAnchorPoint(ccp(0.5,0.5))
    waitLayer:setPosition(ccp(0,0))
    waitLayer:setScaleY(G_VisibleSizeHeight/waitLayer:getContentSize().height)
    self.dialogLayer:addChild(waitLayer,-1)
    local bgFadeIn = CCFadeIn:create(0.5)
    waitLayer:runAction(bgFadeIn)

    -- 颜色遮罩
    local colorLayer = LuaCCScale9Sprite:createWithSpriteFrameName("battle_result_color.png",CCRect(25,25,1,1),function()end)
    colorLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    colorLayer:setAnchorPoint(ccp(0,0))
    colorLayer:setPosition(ccp(0,0))
    waitLayer:addChild(colorLayer,1)


    self.bgLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.bgLayer:setPosition(ccp(self.bgLayer:getPositionX(),self.bgLayer:getPositionY()-100))
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight+200))
    touchDialogBg:setAnchorPoint(ccp(0.5,0.5))
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(touchDialogBg,-1)
    return self.dialogLayer

end







