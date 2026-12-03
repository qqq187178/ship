allianceFubenScene={
	bgLayer,
    clayer,
    sceneSp,
    touchArr={},
    multTouch=false,
    firstOldPos,
    secondOldPos,
    --startPos=ccp(0,100),
    --topPos=ccp(0,-100),
    startPos=ccp(0,0),
    topPos=ccp(0,0),
    minScale=0.8,
    maxScale=1.3,
    isMoving=false,
    isZooming=false,
    autoMoveAddPos,
    touchEnable=true,
    -- touchEnable=false,
    isMoved=false, 
	
	closeBtn=nil,
	fubenTab={},
	-- pointerSp,
    beforeHideIsShow=false, 
    -- checkPointDialog={},
    isShowed=false,
    lastTouchDownPoint=ccp(0,0),
	touchEnabledSp=nil,

    layerNum=4,
    chapterId=1,
    tipIcon=nil,
    isInitFuben=false,
    isClosing=false,
    fubenRewardSd=nil,

    isBossFu=false,
    bossRewardLb=nil,
    timeSp=nil,
    timeLb=nil,
    bossRewardBtn=nil,
    bossDescTv=nil,
}
--convertToWorldSpace
--convertToNodeSpace
--ccpMidpoint
function allianceFubenScene:show()
    -- setmetatable(self.checkPointDialog,{__mode="kv"})
	self.bgLayer=CCLayer:create()
    self.clayer=CCLayer:create()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    if self.isBossFu==true then
        self.sceneSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelBg.png",CCRect(168, 86, 10, 10),function()end)
        self.sceneSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    else
        self.sceneSp=CCSprite:create(G_StoryCheckPointBg)
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.sceneSp:setAnchorPoint(ccp(0,0))
    self.sceneSp:setPosition(ccp(0,0))
	self.clayer:addChild(self.sceneSp,1)

    local sceneScaleX = G_VisibleSizeWidth / self.sceneSp:getContentSize().width
    local sceneScaleY = G_VisibleSizeHeight / self.sceneSp:getContentSize().height
    self.sceneSp:setScaleX(sceneScaleX)
    self.sceneSp:setScaleY(sceneScaleY)
    self.clayer:setContentSize(CCSizeMake(self.sceneSp:getContentSize().width,self.sceneSp:getContentSize().height))
    self.clayer:setPosition(self.startPos)
	self.bgLayer:addChild(self.clayer,3)

    if self.isBossFu==false then

        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local worldSpBatchNode = nil
        if G_isPressedPkg()==false then
            -- 静态图片叠加
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/worldMap/worldMap.plist")
            worldSpBatchNode = CCSpriteBatchNode:create("boatImage/worldMap/worldMap.pvr.ccz")
            self.clayer:addChild(worldSpBatchNode,1)
        else
            -- 静态图片叠加
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/worldMap.plist")
            worldSpBatchNode = CCSpriteBatchNode:create("boatImage/pressedPkg/worldMap.png")
            self.clayer:addChild(worldSpBatchNode,1)
        end
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        -- 海面小图片可视大小
        local spSize = CCSizeMake(152,110)
        for k=1,5*11 do
            local rand = math.random(1,14) 
            -- 随机第一帧
            local tmpSp = CCSprite:createWithSpriteFrameName("worldMap_"..rand..".png")
            tmpSp:setOpacity(175)
            tmpSp:setAnchorPoint(ccp(0,0))
            local x = (k%5-1)*spSize.width
            local y = math.floor(k/5)*spSize.height-100
            tmpSp:setPosition(ccp(x,y))
            worldSpBatchNode:addChild(tmpSp)
            -- self.seaSpBuff[k]=tmpSp
            -- self.seaSpCount = self.seaSpCount + 1
            -- 图片名
            local nameStr
            -- 每一帧
            local frame
            -- 添加海水动画
            local seaArr=CCArray:create()
            -- 随机动画第一帧
            for i=rand,14 do
                nameStr="worldMap_"..i..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                seaArr:addObject(frame)
            end
            if rand > 1 then
                for i=1,rand-1 do
                    nameStr="worldMap_"..i..".png"
                    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    seaArr:addObject(frame)
                end
            end
            local animation=CCAnimation:createWithSpriteFrames(seaArr)
            animation:setDelayPerUnit(0.1)
            local animate=CCAnimate:create(animation)
            local actionRepeat=CCRepeatForever:create(animate)
            tmpSp:runAction(actionRepeat)
        end
        
        -- 添加黑色迷雾效果
        local blackFogSp = CCSprite:createWithSpriteFrameName("story_scene_black1.png")
        blackFogSp:setOpacity(150)
        blackFogSp:setScaleX(G_VisibleSizeWidth/blackFogSp:getContentSize().width)
        blackFogSp:setScaleY(G_VisibleSizeHeight/blackFogSp:getContentSize().height)
        blackFogSp:setAnchorPoint(ccp(0.5,0.5))
        blackFogSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        self.clayer:addChild(blackFogSp,1)
    else
        local titleSize = 40
        if G_getCurChoseLanguage()~="cn" then
            titleSize = 30
        end
        local titleLb = GetTTFLabel(getlocal("alliance_fuben_chapterName_6"),G_t11)
        titleLb:setPosition(ccp(self.sceneSp:getContentSize().width/2,self.sceneSp:getContentSize().height-40))
        self.sceneSp:addChild(titleLb)
    end

    -- self.clayer:setTouchEnabled(false)
    self.clayer:setTouchEnabled(true)
    local function tmpHandler(...)
       return self:touchEvent(...)
    end
	self.clayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-12,true)
    self.clayer:setTouchPriority(-(self.layerNum-1)*20-12)
	
    local function close()
        PlayEffect(audioCfg.mouseClick)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        self.isClosing=true
        if G_WeakTb and G_WeakTb.allianceDialog then
            G_WeakTb.allianceDialog:setDisplay(true)
        end
        if base.allShowedCommonDialog==0 then
            if portScene.clayer~=nil then
                if sceneController.curIndex==0 then
                    portScene:setShow()
                elseif sceneController.curIndex==1 then
                    mainLandScene:setShow()
                elseif sceneController.curIndex==2 then
                    worldScene:setShow()
                end
                mainUI:setShow()
            end
        end
        self:close()
    end
    local topBtnY = G_SH - 50
    local btnPic1, btnPic2 = G_getCloseBtnPicName("closeBtn.png","closeBtn_Down.png")
    local closeBtnItem = GetButtonItem(btnPic1, btnPic2, btnPic2,close,nil,nil,nil);
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0.5))

    closeBtnItem:registerScriptTapHandler(close)

    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-14)
    self.closeBtn:setPosition(ccp(G_VisibleSize.width-closeBtnItem:getContentSize().width, topBtnY))
	self.bgLayer:addChild(self.closeBtn,4)


    local function tipClick()
        PlayEffect(audioCfg.mouseClick)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.isClosing==true then
            do return end
        end

        local sd=smallDialog:new()
        local strTab={}
        local colorTab={}
        if self.isBossFu==true then
            strTab={" ",getlocal("alliance_boss_rule8",{alliancebossCfg.raisingConsume}),getlocal("alliance_boss_rule7")," ",getlocal("alliance_boss_rule6"),getlocal("alliance_boss_rule5"),getlocal("alliance_boss_rule4")," ",getlocal("alliance_boss_rule3"),getlocal("alliance_boss_rule2"),getlocal("alliance_boss_rule1",{alliancebossCfg.exprie})," "}
            colorTab={nil,G_ColorYellow,G_ColorYellow,nil,G_ColorYellow,G_ColorYellow,G_ColorYellow,nil,G_ColorYellow,G_ColorYellow,G_ColorYellow,nil}
        else
            strTab={" ",getlocal("alliance_fuben_scene_tip_9"),getlocal("alliance_fuben_scene_tip_8"),getlocal("alliance_fuben_scene_tip_7"),getlocal("alliance_fuben_scene_tip_6"),getlocal("alliance_fuben_scene_tip_5"),getlocal("alliance_fuben_scene_tip_4")," ",getlocal("alliance_fuben_scene_tip_3"),getlocal("alliance_fuben_scene_tip_2"),getlocal("alliance_fuben_scene_tip_1")," "}
            colorTab={nil,G_ColorYellow,G_ColorYellow,G_ColorYellow,G_ColorYellow,G_ColorYellow,G_ColorYellow,nil,G_ColorYellow,G_ColorYellow,G_ColorYellow,nil}
        end
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,strTab,25,colorTab)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local tipItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",tipClick,nil,nil,nil)
    tipItem:setPosition(0, 0)
    tipItem:setAnchorPoint(CCPointMake(0,0.5))
    tipItem:registerScriptTapHandler(tipClick)
    self.tipIcon = CCMenu:createWithItem(tipItem)
    self.tipIcon:setTouchPriority(-(self.layerNum-1)*20-14)
    if self.isBossFu==true then
        tipItem:setScale(0.85)
        self.tipIcon:setPosition(ccp(G_VisibleSize.width-95,G_VisibleSize.height-175))
    else
        self.tipIcon:setPosition(ccp(G_VisibleSize.width-closeBtnItem:getContentSize().width-tipItem:getContentSize().width, topBtnY))
    end
    self.bgLayer:addChild(self.tipIcon,4)


	sceneGame:addChild(self.bgLayer,self.layerNum)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-11)
	
	local function touch()
	end
	--self.touchEnabledSp=CCLayer:create()
	self.touchEnabledSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),touch)
    self.touchEnabledSp:setAnchorPoint(ccp(0,0))
	-- self.touchEnabledSp:setContentSize(CCSizeMake(self.sceneSp:getContentSize().width+self.sceneSp2:getContentSize().width,self.sceneSp:getContentSize().height))
    self.touchEnabledSp:setContentSize(CCSizeMake(self.sceneSp:getContentSize().width*sceneScaleX,self.sceneSp:getContentSize().height*sceneScaleY))
    self.touchEnabledSp:setPosition(self.startPos)
	--self.touchEnabledSp:setTouchEnabled(true)
	self.touchEnabledSp:setIsSallow(true)
	self.touchEnabledSp:setTouchPriority(-(self.layerNum-1)*20-11)
	sceneGame:addChild(self.touchEnabledSp,self.layerNum)
	self.touchEnabledSp:setOpacity(0)
	
    self:initFuben()
    self.isShowed=true
end
--[[
function allianceFubenScene:removeFuben()
    if self.fubenTab and SizeOfTable(self.fubenTab)>0 then
        if self.isRemoving==nil then
            self.isRemoving=false
        end
        if self.isRemoving==true then
            do return end
        end
        self.isRemoving=true
        for k,v in pairs(self.fubenTab) do
            if v and type(v)=="table" then
                for m,n in pairs(v) do
                    if n and type(n)=="table" then
                        for i,j in pairs(n) do
                            if j then
                                -- if type(j)~="userdata" then
                                    j:removeFromParentAndCleanup(true)
                                -- end
                                j=nil
                            end
                        end
                    else
                        if n then
                            -- if type(n)~="userdata" then
                                n:removeFromParentAndCleanup(true)
                            -- end
                            n=nil
                        end
                    end
                end
                v=nil
            else
                if v then
                    -- if type(v)~="userdata" then
                        v:removeFromParentAndCleanup(true)
                    -- end
                    v=nil
                end
            end
        end
    end
    self.fubenTab=nil
    self.fubenTab={}

    self.isRemoving=false
end
]]
function allianceFubenScene:initFuben()
    if self.isClosing==true then
        do return end
    end
    if self.isInitFuben==true then
        do return end
    end
    self.isInitFuben=true
    local chapterCfg=allianceFubenVoApi:getChapterCfg()
    local sectionCfg=allianceFubenVoApi:getSectionCfg()
    local chapter=chapterCfg[self.chapterId]

    local fubenVo=allianceFubenVoApi:getFuben()
    local unlockId=fubenVo.unlockId or 1
    local killNumTab=fubenVo.killCount or {}
    local awardNumTab=fubenVo.rewardCount or {}
    local tankNumTab=fubenVo.tank or {}

    local function clickHandler(object,name,tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.isClosing==true then
            do return end
        end

        local chapterCfg=allianceFubenVoApi:getChapterCfg()
        local sectionCfg=allianceFubenVoApi:getSectionCfg()
        local chapter=chapterCfg[self.chapterId]
        local fubenVo=allianceFubenVoApi:getFuben()
        local unlockId=fubenVo.unlockId or 1
        local killNumTab=fubenVo.killCount or {}
        local awardNumTab=fubenVo.rewardCount or {}
        local tankNumTab=fubenVo.tank or {}

        local fubenId=(self.chapterId-1)*chapter.maxNum+tag
        if unlockId<fubenId then
            do return end
        end
        PlayEffect(audioCfg.mouseClick)

        if self.fubenTab[tag].fubenSp then
            base:setWait()
            local isCall=true
            if type(self.fubenTab[tag].fubenSp)=="table" then
                for k,v in pairs(self.fubenTab[tag].fubenSp) do
                    -- if v and type(v)=="table" then
                    --     for m,n in pairs(v) do
                    --         local delayAction=CCDelayTime:create(0.6)
                    --         local fadeOut=CCTintTo:create(0.3,80,80,80)
                    --         local fadeIn=CCTintTo:create(0.3,255,255,255)
                    --         local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)

                    --         n:runAction(seq)
                    --         if isCall then
                    --             n:runAction(seq3)
                    --             isCall=false
                    --         end
                    --     end
                    -- else
                        local delayAction=CCDelayTime:create(0.6)
                        local fadeOut=CCTintTo:create(0.3,80,80,80)
                        local fadeIn=CCTintTo:create(0.3,255,255,255)
                        local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
                        local function callBack(...)
                            base:cancleWait()

                            local fubenId=(self.chapterId-1)*chapter.maxNum+tag
                            local fuben=sectionCfg[fubenId]
                            require "luascript/script/game/scene/gamedialog/allianceDialog/allianceFubenDialog"
                            local td = allianceFubenDialog:new(fubenId)
                            local tbArr={}
                            local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal(fuben.name),true,self.layerNum+1)
                            sceneGame:addChild(vd,self.layerNum+1)
                        end
                        local callFunc=CCCallFunc:create(callBack)
                        local seq3=CCSequence:createWithTwoActions(delayAction,callFunc)

                        v:runAction(seq)
                        if isCall then
                            v:runAction(seq3)
                            isCall=false
                        end
                    -- end
                end
            else
                local delayAction=CCDelayTime:create(0.6)
                local fadeOut=CCTintTo:create(0.3,80,80,80)
                local fadeIn=CCTintTo:create(0.3,255,255,255)
                local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
                local function callBack(...)
                    base:cancleWait()

                    local fubenId=(self.chapterId-1)*chapter.maxNum+tag
                    local fuben=sectionCfg[fubenId]
                    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceFubenDialog"
                    local td = allianceFubenDialog:new(fubenId)
                    local tbArr={}
                    local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal(fuben.name),true,self.layerNum+1)
                    sceneGame:addChild(vd,self.layerNum+1)
                end
                local callFunc=CCCallFunc:create(callBack)
                local seq3=CCSequence:createWithTwoActions(delayAction,callFunc)

                self.fubenTab[tag].fubenSp:runAction(seq)
                self.fubenTab[tag].fubenSp:runAction(seq3)
            end 
        end

        --[[
        if self.fubenTab[tag].gunSp then
            if type(self.fubenTab[tag].gunSp)=="table" then
                for k,v in pairs(self.fubenTab[tag].gunSp) do
                    if v and type(v)=="table" then
                        for m,n in pairs(v) do
                            if n then
                                local delayAction=CCDelayTime:create(0.6)
                                local fadeOut=CCTintTo:create(0.3,80,80,80)
                                local fadeIn=CCTintTo:create(0.3,255,255,255)
                                local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)

                                n:runAction(seq)
                            end
                        end
                    else
                        if v then
                            local delayAction=CCDelayTime:create(0.6)
                            local fadeOut=CCTintTo:create(0.3,80,80,80)
                            local fadeIn=CCTintTo:create(0.3,255,255,255)
                            local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)

                            v:runAction(seq)
                        end
                    end
                end
            else
                local delayAction=CCDelayTime:create(0.6)
                local fadeOut=CCTintTo:create(0.3,80,80,80)
                local fadeIn=CCTintTo:create(0.3,255,255,255)
                local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)

                self.fubenTab[tag].gunSp:runAction(seq)
            end 
        end
        ]]
    end

    local function rewardHandler(object,name,tag)
        PlayEffect(audioCfg.mouseClick)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.isClosing==true then
            do return end
        end
        local fubenId=(self.chapterId-1)*chapter.maxNum+tag
        local fuben=sectionCfg[fubenId]
        local costDonate=tonumber(fuben.raisingConsume)
        local canUseDonate=allianceMemberVoApi:getCanUseDonate(playerVoApi:getUid())

        local function fubenRewardHandler()
            if canUseDonate<costDonate then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8038"),30)
                do return end
            end
            local function rewardCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    -- local reward=playerCfg.newGifts[3].award
                    local reward=sData.data.reward
                    local rewardTab=FormatItem(reward)

                    for k,v in pairs(rewardTab) do
                        G_addPlayerAward(v.type,v.key,v.id,v.num)
                    end
                    G_showRewardTip(rewardTab)

                    local fubenVo=allianceFubenVoApi:getFuben()
                    local killNumTab=fubenVo.killCount or {}
                    local awardNumTab=fubenVo.rewardCount or {}
                    local fubenId1=(self.chapterId-1)*chapter.maxNum+tag
                    allianceFubenVoApi:setRewardCount(fubenId1)

                    local uid=playerVoApi:getUid()
                    allianceMemberVoApi:setUseDonate(uid,allianceMemberVoApi:getUseDonate(uid)+costDonate)
                    -- allianceMemberVoApi:setDonate(uid,canUseDonate-costDonate)

                    if acHeartOfIronVoApi then
                        acHeartOfIronVoApi:updateNum("acrd",1)
                    end
                    
                    self:refresh()
                end
            end
            socketHelper:achallengeGetreward(fubenId,rewardCallback)
        end
        if costDonate>0 then
            self.fubenRewardSd=smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),fubenRewardHandler,getlocal("dialog_title_prompt"),getlocal("alliance_fuben_reward_need",{costDonate}),nil,self.layerNum+1)
            if self.fubenRewardSd then
                G_AllianceDialogTb["fubenRewardSd"]=self.fubenRewardSd
            end
        else
            fubenRewardHandler()
        end
    end

    if self.isBossFu==true then --副本boss关卡
        self:initFubenBoss()
    else
        for i=1,chapter.maxNum do
            local fubenId=(self.chapterId-1)*chapter.maxNum+i
            local fuben=sectionCfg[fubenId]

            local tankTotalNum=0
            local tankNum=0
            local tankTab=FormatItem(fuben.tank)
            for k,v in pairs(tankTab) do
                if v then
                    tankTotalNum=tankTotalNum+v.num
                end
            end
            local tankFubenTab=tankNumTab[fubenId] or {}
            if tankFubenTab and SizeOfTable(tankFubenTab)>0 then
                for k,v in pairs(tankFubenTab) do
                    if v and tonumber(v[2]) then
                        tankNum=tankNum+tonumber(v[2])
                    end
                end
            end

            local isUnlock=false
            if fubenId<=unlockId then
                isUnlock=true
            end

            local isKill=false
            if tankNum<=0 then
                isKill=true
            end
            for k,v in pairs(killNumTab) do
                if tonumber(v)==fubenId then
                    isKill=true
                end
            end
            -- if tankNum<=0 then
            --     isKill=true
            -- else
            --     isKill=false
            -- end

            local isReward=false
            for k,v in pairs(awardNumTab) do
                if tonumber(v)==fubenId then
                    isReward=true
                end
            end

            local fubenSpPosX=fuben.pos[1].x
            local fubenSpPosY=G_VisibleSizeHeight-fuben.pos[1].y
            if fuben.pos[2] then
                fubenSpPosX=fuben.pos[2].x
                fubenSpPosY=G_VisibleSizeHeight-fuben.pos[2].y
            end
            local iphone5Space=50
            if G_isIphone5()==true or G_isIphoneX() == true then
                fubenSpPosY=fubenSpPosY-iphone5Space
            end

            if self.fubenTab[i]==nil then
                self.fubenTab[i]={}
            end

            local fubenSp
            local lockSp
            local nameLabelBg
            local nameLabel
            local boxSp
            local boxOpenSp

            local arowData=fuben.arow
            if arowData~=nil then
                local arowX,arowY,arowRotation,bFlip=arowData.x,G_VisibleSizeHeight-arowData.y,arowData.rotation,arowData.bFlip
                if arowX~=nil and arowY~=nil and arowRotation~=nil then
                    --local arowSp=CCSprite:create("boatImage/story/CheckPointArow.png")
                    local arowSp=CCSprite:createWithSpriteFrameName("fubenArow.png")
                    --arowSp:setAnchorPoint(ccp(0,0))
                    arowSp:setPosition(ccp(arowX,arowY))
                    if G_isIphone5()==true or G_isIphoneX() ==true then
                        arowSp:setPosition(ccp(arowX,arowY-iphone5Space))
                    end
                    arowSp:setRotation(arowRotation)
                    arowSp:setFlipX(bFlip)
                    arowSp:setScale(0.8)

                    self.clayer:addChild(arowSp,1)

                    self.fubenTab[i].arowSp=arowSp
                end
            end


            local scale=0.6
            -- local style1


            if i==5 then
                boxOpenSp=CCSprite:createWithSpriteFrameName("SeniorBoxOpen.png")
                boxSp=LuaCCSprite:createWithSpriteFrameName("SeniorBox.png",rewardHandler)
                boxOpenSp:setPosition(ccp(fubenSpPosX,fubenSpPosY-60))
                boxSp:setPosition(ccp(fubenSpPosX,fubenSpPosY-60))
            else
                boxOpenSp=CCSprite:createWithSpriteFrameName("CommonBoxOpen.png")
                boxSp=LuaCCSprite:createWithSpriteFrameName("CommonBox.png",rewardHandler)
                boxOpenSp:setPosition(ccp(fubenSpPosX,fubenSpPosY))
                boxSp:setPosition(ccp(fubenSpPosX,fubenSpPosY))
            end
            boxSp:setTag(i)
            boxSp:setTouchPriority(-(self.layerNum-1)*20-13)
            boxSp:setIsSallow(false) 

            self.fubenTab[i].boxSp=boxSp
            self.fubenTab[i].boxOpenSp=boxOpenSp

            self.clayer:addChild(boxSp,1)
            self.clayer:addChild(boxOpenSp,1)



            if self.fubenTab[i].fubenSp==nil then
                self.fubenTab[i].fubenSp={}
            end
            -- if self.fubenTab[i].gunSp==nil then
            --     self.fubenTab[i].gunSp={}
            -- end
            local fubenSpTab={}

            if i==chapter.maxNum and SizeOfTable(fuben.icon)>1 then
                for k,v in pairs(fuben.icon) do
                    fubenSp=LuaCCSprite:createWithSpriteFrameName(v,clickHandler)
                    fubenSp:setPosition(ccp(fuben.pos[k].x,G_VisibleSizeHeight-fuben.pos[k].y))
                    if G_isIphone5()==true or G_isIphoneX() == true then
                        fubenSp:setPosition(ccp(fuben.pos[k].x,G_VisibleSizeHeight-fuben.pos[k].y-iphone5Space))
                    end
                    fubenSp:setTag(i)
                    -- if k==2 then
                        fubenSp:setScale(scale)
                    -- end

                    fubenSp:setTouchPriority(-(self.layerNum-1)*20-13)
                    fubenSp:setIsSallow(false)

                    self.clayer:addChild(fubenSp,2)

                    -- style1=Split(v,".png")
                    -- local style1Str=style1[1].."_1.".."png"
                    -- local gunSp=CCSprite:createWithSpriteFrameName(style1Str)

                    -- if gunSp~=nil then
                    --     gunSp:setPosition(getCenterPoint(fubenSp))
                    --     fubenSp:addChild(gunSp)
                    --     gunSp:setTag(i)
                    --     table.insert(self.fubenTab[i].gunSp,gunSp)
                    -- end

                    table.insert(self.fubenTab[i].fubenSp,fubenSp)
                end

            else
                fubenSp=LuaCCSprite:createWithSpriteFrameName(fuben.icon[1],clickHandler)
                -- style1=Split(fuben.icon[1],".png")
                fubenSp:setScale(scale)
            
                fubenSp:setTouchPriority(-(self.layerNum-1)*20-13)
                fubenSp:setIsSallow(false)

                fubenSp:setPosition(ccp(fubenSpPosX,fubenSpPosY))
                fubenSp:setTag(i)

                self.clayer:addChild(fubenSp,2)
                self.fubenTab[i].fubenSp=fubenSp

                -- local style1Str=style1[1].."_1.".."png"
                -- local gunSp=CCSprite:createWithSpriteFrameName(style1Str)
                -- -- self.chapterTab[chapterCfg.index].tankSp=gunSp
                -- if gunSp~=nil then
                --     gunSp:setPosition(getCenterPoint(fubenSp))
                --     fubenSp:addChild(gunSp)
                --     gunSp:setTag(i)
                --     self.fubenTab[i].gunSp=gunSp
                -- end
            end


            lockSp=CCSprite:createWithSpriteFrameName("LockIcon.png")
            if fubenId==3 then
                lockSp:setPosition(ccp(fubenSpPosX,fubenSpPosY+15))
            else
                lockSp:setPosition(ccp(fubenSpPosX,fubenSpPosY))
            end
            self.clayer:addChild(lockSp,3)
            self.fubenTab[i].lockSp=lockSp

            local nameTempLabel = GetTTFLabel("",G_t11)

            if isKill then
                nameLabel=GetTTFLabel(getlocal("alliance_fuben_award_name",{fubenId}),G_t11)
                nameTempLabel:setString(getlocal("alliance_fuben_award_name",{fubenId}))
            else
                nameLabel=GetTTFLabelWrap(getlocal(fuben.name),G_t11,CCSizeMake(280,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                nameTempLabel:setString(getlocal(fuben.name))
            end
            local nameLabelWidth 
            if nameTempLabel:getContentSize().width>=nameLabel:getContentSize().width then
                nameLabelWidth = nameLabel:getContentSize().width
            else
                nameLabelWidth = nameTempLabel:getContentSize().width
            end
            local lbWidth=200

            local capInSet = CCRect(42, 26, 10, 10)
            local function cellClick(hd,fn,idx)
            end
            local serverTxtSp=LuaCCScale9Sprite:createWithSpriteFrameName("ServerTxtBtn.png",capInSet,cellClick)

            local serverTxtSpHeight = 45
            if nameLabel:getContentSize().height+20>serverTxtSpHeight then
                serverTxtSpHeight = nameLabel:getContentSize().height+20
            end
            if nameLabelWidth+20>lbWidth then
                serverTxtSp:setContentSize(CCSizeMake(nameLabelWidth+20,serverTxtSpHeight))
            else
                serverTxtSp:setContentSize(CCSizeMake(lbWidth,serverTxtSpHeight))
            end

            serverTxtSp:ignoreAnchorPointForPosition(false)
            serverTxtSp:setAnchorPoint(ccp(0.5,0.5))
            serverTxtSp:setIsSallow(false)
            serverTxtSp:setTouchPriority(-(self.layerNum-1)*20-12)

            local lableY=fubenSpPosY
            if fubenSp then
                if isKill==false then
                    lableY=lableY-fubenSp:getContentSize().height/2*scale-10
                    if i==1 or i==2 then
                        -- lableY=lableY
                    elseif i==3 then
                        lableY=lableY+10--50
                    elseif i==4 then
                        lableY=lableY+20
                    elseif i==5 then
                        lableY=lableY-50--60
                        fubenSpPosX=fubenSpPosX-10
                    end
                else 
                    if i==5 then
                        lableY=lableY-130
                    else
                        lableY=lableY-fubenSp:getContentSize().height/2*scale+10
                    end
                end
            end
            serverTxtSp:setPosition(ccp(fubenSpPosX,lableY))
            self.clayer:addChild(serverTxtSp,2)

            nameLabel:setPosition(getCenterPoint(serverTxtSp))
            serverTxtSp:addChild(nameLabel)
            self.fubenTab[i].serverTxtSp=serverTxtSp
            self.fubenTab[i].nameLabel=nameLabel
            
            local percentStr=""
            local percent=(tankNum/tankTotalNum)*100

            local proScaleX=0.56
            AddProgramTimer(self.clayer,ccp(fubenSpPosX,lableY-nameLabel:getContentSize().height/2-25),1000+fubenId,2000+fubenId,percentStr,"skillBg.png","skillBar.png",3000+fubenId,proScaleX)
            local ccprogress=self.clayer:getChildByTag(1000+fubenId)
            ccprogress=tolua.cast(ccprogress,"CCProgressTimer")
            ccprogress:setPercentage(percent)
            self.fubenTab[i].ccprogress=ccprogress

            local ccprogressBg=self.clayer:getChildByTag(3000+fubenId)
            ccprogressBg=tolua.cast(ccprogressBg,"CCSprite")
            self.fubenTab[i].ccprogressBg=ccprogressBg
        end
    end

    self:refresh()

    self.isInitFuben=false
end

function allianceFubenScene:initFubenBoss()
    -- boss信息背景图
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bossInfoBg = CCSprite:create("public/allianceBoss/allianceBossBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bossInfoBg:setAnchorPoint(ccp(0.5,0.5))
    bossInfoBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    local bgScaleX = 598/bossInfoBg:getContentSize().width
    local bgScaleY = 910/bossInfoBg:getContentSize().height
    if G_VisibleSizeHeight<1136 then
        bgScaleX = 1
        bgScaleY = 1
    end 
    bossInfoBg:setScaleX(bgScaleX)
    bossInfoBg:setScaleY(bgScaleY)
    self.clayer:addChild(bossInfoBg,2)  

    -- boss名字
    local bossNameBg = CCSprite:createWithSpriteFrameName("attribute_title.png")
    bossNameBg:setAnchorPoint(ccp(0.5,1))
    bossNameBg:setPosition(ccp(bossInfoBg:getContentSize().width/2,bossInfoBg:getContentSize().height))
    bossNameBg:setScaleX(1/bgScaleX)
    bossNameBg:setScaleY(1.2/bgScaleY)
    bossInfoBg:addChild(bossNameBg)

    local bossNameLb = GetTTFLabel(getlocal("alliance_boss_name"),28)
    bossNameLb:setAnchorPoint(ccp(0.5,0.5))
    bossNameLb:setPosition(ccp(bossInfoBg:getContentSize().width/2,bossInfoBg:getContentSize().height-bossNameBg:getContentSize().height*(1.2/bgScaleY)/2))
    bossNameLb:setScaleX(1/bgScaleX)
    bossNameLb:setScaleY(1/bgScaleY)
    bossInfoBg:addChild(bossNameLb)

    -- boss介绍
    local tvText=getlocal("alliance_boss_desc")
    local tvColor=G_ColorServerLocalBlue
    local tvAlignment=kCCTextAlignmentCenter
    local bossDescTv=G_LabelTableView(CCSizeMake(340,170),tvText,25,tvAlignment,tvColor)
    bossDescTv:setTableViewTouchPriority(-(self.layerNum-1)*20-13)
    bossDescTv:setPosition(232,12)
    bossDescTv:setScaleX(1/bgScaleX)
    bossDescTv:setScaleY(1/bgScaleY)
    bossInfoBg:addChild(bossDescTv)
    self.bossDescTv=bossDescTv

    local reward=allianceFubenVoApi:getBossFubenRewards()
    if reward then
        reward=FormatItem(reward)
        reward=reward[1]
        local rewardDialog=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
        rewardDialog:setContentSize(CCSizeMake(190,170*bgScaleY))
        rewardDialog:setAnchorPoint(ccp(0,0))
        rewardDialog:setPosition(20,10)
        rewardDialog:setScaleX(1/bgScaleX)
        rewardDialog:setScaleY(1/bgScaleY)
        rewardDialog:setOpacity(0)
        bossInfoBg:addChild(rewardDialog)

        local function showPropInfo()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local bcount=allianceFubenVoApi:getAllianceBossRewardCount()
            if bcount>0 then
                local costDonate=tonumber(alliancebossCfg.raisingConsume)
                local canUseDonate=allianceMemberVoApi:getCanUseDonate(playerVoApi:getUid())
                if canUseDonate<costDonate then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8038"),30)
                    do return end
                end
                local function rewardsCallBack(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        local reward=sData.data.reward
                        local rewardTab=FormatItem(reward)
                        for k,v in pairs(rewardTab) do
                            G_addPlayerAward(v.type,v.key,v.id,v.num)
                        end
                        allianceFubenVoApi:setBossRewardCount(1)
                        local uid=playerVoApi:getUid()
                        allianceMemberVoApi:setUseDonate(uid,allianceMemberVoApi:getUseDonate(uid)+costDonate)
                        --弹出奖励面板
                        G_showRewardTip(rewardTab)
                        self:refresh()
                        allianceFubenVoApi:setFlag(1,0)
                    end
                end
                socketHelper:allianceRewardGetOneTime(nil,1,rewardsCallBack)
            else
                propInfoDialog:create(sceneGame,reward,self.layerNum+1,nil,nil,nil,nil,nil,nil,true)
            end
        end
        local boxSp=LuaCCSprite:createWithSpriteFrameName(reward.pic,showPropInfo)
        boxSp:setAnchorPoint(ccp(0.5,0.5))
        boxSp:setPosition(ccp(rewardDialog:getContentSize().width/2,rewardDialog:getContentSize().height*2/3))
        boxSp:setTouchPriority(-(self.layerNum-1)*20-13)
        rewardDialog:addChild(boxSp)
        self.bossRewardBtn=boxSp

        local textSize=25
        if G_isLongLanguage() then
            textSize=18
        end
        local rewardNameLb=GetTTFLabelWrap(reward.name,textSize,CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        rewardNameLb:setAnchorPoint(ccp(0.5,1))
        rewardNameLb:setPosition(ccp(boxSp:getPositionX(),boxSp:getPositionY()-boxSp:getContentSize().height/2+10))
        rewardDialog:addChild(rewardNameLb)
        local bcount=allianceFubenVoApi:getAllianceBossRewardCount()
        local countLb=GetTTFLabel(getlocal("propInfoNum",{bcount}),G_t11)
        countLb:setAnchorPoint(ccp(0.5,1))
        countLb:setPosition(ccp(boxSp:getPositionX(),rewardNameLb:getPositionY()-rewardNameLb:getContentSize().height-5))
        rewardDialog:addChild(countLb)
        self.bossRewardLb=countLb

        if bcount>0 then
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
    end

    -- 显示军团boss详情界面
    local function showDetail()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.bossDescTv then
            if self.bossDescTv:getScrollEnable()==true and self.bossDescTv:getIsScrolled()==true then
                do return end
            end
        end
        local killCount=allianceFubenVoApi:getAllianceBossKillCount()
        local function allianceBossGetHandler(fn,bossdata)
            local cret,cData=base:checkServerData(bossdata)
            if cret==true then
                local curKill=allianceFubenVoApi:getAllianceBossKillCount()
                if tonumber(curKill)~=tonumber(killCount) then
                    allianceFubenVoApi:setFlag(1,0)
                end
                require "luascript/script/game/scene/gamedialog/allianceDialog/allianceFubenDialog"
                local td = allianceFubenDialog:new(0,true)
                local tbArr={}
                local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_fuben_chapterName_6"),true,self.layerNum+1)
                sceneGame:addChild(vd,self.layerNum+1)
            end
        end
        socketHelper:allianceBossGet(allianceBossGetHandler)
    end
    local capInSet=CCRect(20, 20, 10, 10)
    local showBossItem=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge.png",showDetail,nil,getlocal("tankAtk"),28)
    showBossItem:setAnchorPoint(ccp(0.5,0.5))
    showBossItem:setPosition(ccp(G_VisibleSizeWidth/2,58))
    local showBossMenu = CCMenu:createWithItem(showBossItem)
    showBossMenu:setPosition(ccp(0,0))
    showBossMenu:setTouchPriority(-(self.layerNum-1)*20-13)
    self.clayer:addChild(showBossMenu,2)

    -- local bossTankIcon=CCSprite:createWithSpriteFrameName("t99999_1.png")
    -- bossTankIcon:setScale(0.3)
    -- bossTankIcon:setAnchorPoint(ccp(0,1))
    -- bossTankIcon:setPosition(10,bossMainSP:getContentSize().height-20)
    -- bossMainSP:addChild(bossTankIcon)
    -- local bossW=bossTankIcon:getContentSize().width*bossTankIcon:getScaleX()
    -- local bossH=bossTankIcon:getContentSize().height*bossTankIcon:getScaleY()

    -- local sectionRect=CCRect(0, 0, 177, 111)
    -- local sectionW=200
    -- local sectionH=120
    -- local sectionbg1=LuaCCScale9Sprite:createWithSpriteFrameName("alliance_boss_dissectionbg.png",sectionRect,nilFun)
    -- sectionbg1:setContentSize(CCSizeMake(sectionW,sectionH))
    -- sectionbg1:setAnchorPoint(ccp(0,1))
    -- sectionbg1:setPosition(20,bossTankIcon:getPositionY()-bossH-20)
    -- bossMainSP:addChild(sectionbg1,2)
    -- local section1=CCSprite:createWithSpriteFrameName("alliance_boss_dissection2.png")
    -- -- section1:setScale(0.2)
    -- section1:setPosition(sectionbg1:getContentSize().width/2,sectionbg1:getContentSize().height/2)
    -- sectionbg1:addChild(section1)

    -- local sectionbg2=LuaCCScale9Sprite:createWithSpriteFrameName("alliance_boss_dissectionbg.png",sectionRect,nilFun)
    -- sectionbg2:setContentSize(CCSizeMake(sectionW,sectionH))
    -- sectionbg2:setAnchorPoint(ccp(0,1))
    -- sectionbg2:setPosition(20,sectionbg1:getPositionY()-sectionbg1:getContentSize().height-20)
    -- bossMainSP:addChild(sectionbg2,2)
    -- local section2=CCSprite:createWithSpriteFrameName("alliance_boss_dissection1.png")
    -- -- section2:setScale(0.2)
    -- section2:setPosition(sectionbg2:getContentSize().width/2,sectionbg2:getContentSize().height/2)
    -- sectionbg2:addChild(section2)

    -- local descMainSP=LuaCCScale9Sprite:createWithSpriteFrameName("equipBg_gray.png",CCRect(20, 20, 1, 1),nilFun)
    -- descMainSP:setContentSize(CCSizeMake(210,bossMainSP:getContentSize().height-60))
    -- descMainSP:setAnchorPoint(ccp(0,0.5))
    -- descMainSP:setPosition(bossMainSP:getContentSize().width-descMainSP:getContentSize().width-10,bossMainSP:getContentSize().height/2)
    -- bossMainSP:addChild(descMainSP)

    -- local arrow1=LuaCCScale9Sprite:createWithSpriteFrameName("samllmap_line1.png",CCRect(40,10,20,5),nilFun)
    -- arrow1:setContentSize(CCSizeMake(bossMainSP:getContentSize().width,24))
    -- arrow1:setAnchorPoint(ccp(0,1))
    -- arrow1:setPosition(-10,arrow1:getContentSize().height/2)
    -- bossMainSP:addChild(arrow1,2)
    -- local arrow2=LuaCCScale9Sprite:createWithSpriteFrameName("samllmap_line2.png",CCRect(0,0,50,2),nilFun)
    -- arrow2:setContentSize(CCSizeMake(120,2))
    -- arrow2:setAnchorPoint(ccp(0,1))
    -- arrow2:setPosition(arrow1:getContentSize().width-10,0)
    -- arrow2:setRotation(60)
    -- bossMainSP:addChild(arrow2,2)

    -- local smallMap=LuaCCScale9Sprite:createWithSpriteFrameName("boss_fuben_smallmap.png",CCRect(0,0,184,156),showDetail)
    -- smallMap:setContentSize(CCSizeMake(184,156))
    -- smallMap:setAnchorPoint(ccp(1,0))
    -- smallMap:setPosition(G_VisibleSize.width,180)
    -- smallMap:setTouchPriority(-(self.layerNum-1)*20-13)
    -- self.clayer:addChild(smallMap,1)
    -- local smallMapPoint=CCSprite:createWithSpriteFrameName("localWar_miniMap_point1.png")
    -- smallMapPoint:setAnchorPoint(ccp(0,0))
    -- smallMapPoint:setPosition(28,50)
    -- smallMap:addChild(smallMapPoint,1)

    -- local pointNameLb=GetTTFLabel(getlocal("alliance_fuben_chapterName_6"),25)
    -- local pointSp=LuaCCScale9Sprite:createWithSpriteFrameName("ServerTxtBtn.png",CCRect(42, 26, 10, 10),nilFun)
    -- pointSp:setContentSize(CCSizeMake(150,pointNameLb:getContentSize().height+20))
    -- pointSp:ignoreAnchorPointForPosition(false)
    -- pointSp:setAnchorPoint(ccp(0.5,1))
    -- pointSp:setPosition(ccp(smallMap:getContentSize().width/2,-10))
    -- smallMap:addChild(pointSp)
    -- pointNameLb:setPosition(ccp(pointSp:getContentSize().width/2,pointSp:getContentSize().height/2))
    -- pointSp:addChild(pointNameLb)

    -- local state,lefttime=allianceFubenVoApi:getFubenBossState()   
    -- local timeSp=LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(60, 20, 1, 1),nilFun)
    -- timeSp:setContentSize(CCSizeMake(200,40))
    -- timeSp:setAnchorPoint(ccp(0.5,0))
    -- timeSp:setPosition(ccp(pointSp:getContentSize().width/2,pointSp:getContentSize().height))
    -- pointSp:addChild(timeSp)
    -- local timeLb=GetTTFLabel(getlocal("alliance_boss_back",{lefttime.."s"}),25)
    -- timeLb:setPosition(ccp(timeSp:getContentSize().width/2,timeSp:getContentSize().height/2))
    -- timeSp:addChild(timeLb,1)
    -- timeLb:setColor(G_ColorYellowPro)
    -- timeSp:setVisible(false)
    -- self.timeSp=timeSp
    -- self.timeLb=timeLb
    -- if state==2 and tonumber(lefttime)>0 then
    --     timeSp:setVisible(true)
    -- end

    
end

function allianceFubenScene:touchEvent(fn,x,y,touch)
    do return end
    --[[
    if fn=="began" then
        if self.touchEnable==false or SizeOfTable(self.touchArr)>=2 or newGuidMgr:isNewGuiding()==true then
             return 0
        end
        self.isMoved=false
        self.touchArr[touch]=touch
        local touchIndex=0
        for k,v in pairs(self.touchArr) do
            local temTouch= tolua.cast(v,"CCTouch")
            if self and temTouch then
                if touchIndex==0 then
                     self.firstOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                else
                     self.secondOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                end
            end
            touchIndex=touchIndex+1
        end
        if touchIndex==1 then
            self.secondOldPos=nil
            self.lastTouchDownPoint=self.firstOldPos
        end
        if SizeOfTable(self.touchArr)>1 then
            self.multTouch=true
        else
            self.multTouch=false
        end
        return 1
    elseif fn=="moved" then
        if self.touchEnable==false or newGuidMgr:isNewGuiding()==true then
             do
                return
             end
        end
        self.isMoved=true
        if self.multTouch==true then --双点触摸

        else --单点触摸
             local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
             local moveDisPos=ccpSub(curPos,self.firstOldPos)
             local moveDisTmp=ccpSub(curPos,self.lastTouchDownPoint)
              if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<3 then
                 self.isMoved=false
                 do
                    return
                 end
             end
             --self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x)*3,(curPos.y-self.firstOldPos.y)*3)
             self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x)*3,0)
             local tmpPos=ccpAdd(ccp(self.clayer:getPosition()),ccp(moveDisPos.x,0))
             self.clayer:setPosition(tmpPos)
             self:checkBound()
             self.firstOldPos=curPos
             self.isMoving=true
        end
    elseif fn=="ended" then
        if self.touchEnable==false or newGuidMgr:isNewGuiding()==true then
             do
                return
             end
        end
       if self.touchArr[touch]~=nil then
           self.touchArr[touch]=nil
           local touchIndex=0
            for k,v in pairs(self.touchArr) do
                if touchIndex==0 then
                     self.firstOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                else
                     self.secondOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                end
                touchIndex=touchIndex+1
            end
            if touchIndex==1 then
                self.secondOldPos=nil
            end
            if SizeOfTable(self.touchArr)>1 then
                self.multTouch=true
            else
                self.multTouch=false
            end
       end
       if  self.isMoving==true then
            self.isMoving=false
            local tmpToPos=ccpAdd(ccp(self.clayer:getPosition()),self.autoMoveAddPos)
            tmpToPos=self:checkBound(tmpToPos)

            local ccmoveTo=CCMoveTo:create(0.15,tmpToPos)
            local cceaseOut=CCEaseOut:create(ccmoveTo,3)
            self.clayer:runAction(cceaseOut)
       end
    else
        self.touchArr=nil
        self.touchArr={}
    end
    ]]
end


function allianceFubenScene:checkBound(pos)
		local tmpPos
		if pos==nil then
		   	tmpPos= ccp(self.clayer:getPosition())
		else
		   	tmpPos=pos
		end
		if tmpPos.x>0 then
		    tmpPos.x=0
		-- elseif tmpPos.x<(G_VisibleSize.width-(self.sceneSp:boundingBox().size.width+self.sceneSp2:boundingBox().size.width)) then
		--    	tmpPos.x=G_VisibleSize.width-(self.sceneSp:boundingBox().size.width+self.sceneSp2:boundingBox().size.width)
		-- end
        elseif tmpPos.x<(G_VisibleSize.width-(self.sceneSp:boundingBox().size.width)) then
            tmpPos.x=G_VisibleSize.width-(self.sceneSp:boundingBox().size.width)
        end

		if pos==nil then
		   	self.clayer:setPosition(tmpPos)
		else
		   	return tmpPos
		end
end



function allianceFubenScene:focusOn()
    if self and self.clayer then
        self.clayer:setPosition(ccp(0,0))
        if self.touchEnabledSp then
            self.touchEnabledSp:setPosition(ccp(0,0))
            self.touchEnabledSp:setVisible(true)
        end
        self:checkBound()
    end
end



function allianceFubenScene:setShow(layerNum,chapterId)
    if chapterId then
        self.chapterId=chapterId
    end
    if layerNum then
        self.layerNum=layerNum
    else
        self.layerNum=4
    end

    self.isBossFu=allianceFubenVoApi:isBossFuben(chapterId)

    -- self:close()

    -- base:setWait()
    self.isShowed=true
    -- if self.bgLayer==nil then
        self:show()
	-- else
	-- 	self:refresh()
 --    end
	-- if self.touchEnabledSp then
	-- 	self.touchEnabledSp:setPosition(self.startPos)
	-- end
	self:focusOn()
    self.touchEnable=true
    -- self.touchEnable=false

    G_AllianceDialogTb["allianceFubenScene"]=self

    if G_WeakTb and G_WeakTb.allianceDialog then
        G_WeakTb.allianceDialog:setDisplay(false)
    end

    --[[
    -- self.isMoved=false 
    self.bgLayer:setVisible(false)
  --   if newGuidMgr:isNewGuiding()==true then
		-- if self.pointerSp~=nil then
  --       	self.pointerSp:setVisible(false)
		-- end
  --   else
		-- if self.pointerSp~=nil then
	 --        self.pointerSp:setVisible(true)
		-- end
  --   end
    local fadeIn=CCFadeOutDownTiles:create(0.5,CCSizeMake(16,12))
    local back=fadeIn:reverse()
    

    local function callBack()
            self.bgLayer:setVisible(true)
    end
    local callFunc=CCCallFunc:create(callBack)
    local carray=CCArray:create()
        --carray:addObject(back)
        carray:addObject(callFunc)
    local spawn=CCSpawn:create(carray)

    local function hideUIHandler()
        self.bgLayer:stopAllActions()
        if portScene.clayer~=nil then
            if sceneController.curIndex==0 then
                portScene:setHide()
            elseif sceneController.curIndex==1 then
                mainLandScene:setHide()
            elseif sceneController.curIndex==2 then
                worldScene:setHide()
            end
            mainUI:setHide()
        end
        base:cancleWait()
    end
    local hideUIFunc=CCCallFunc:create(hideUIHandler)
    local seq=CCSequence:createWithTwoActions(spawn,hideUIFunc)
    self.bgLayer:runAction(seq)
    ]]
end

function allianceFubenScene:setShowWhenEndBattle()
 --    if self.bgLayer==nil then
 --        -- self:setShow()
	-- else
	-- 	self:refresh()
 --    end
    if self and self.bgLayer~=nil then
        if self.beforeHideIsShow==true then
            self:focusOn()
            self.touchEnable=true
            -- self.touchEnable=false
            -- self.isMoved=false 
            self.bgLayer:setVisible(true)
            self.isShowed=true
        end
    elseif base.allShowedCommonDialog==0 then
        if portScene.clayer~=nil then
            if sceneController.curIndex==0 then
                portScene:setShow()
            elseif sceneController.curIndex==1 then
                mainLandScene:setShow()
            elseif sceneController.curIndex==2 then
                worldScene:setShow()
            end
            mainUI:setShow()
        end
    end
end
function allianceFubenScene:setHide(hasAnim)
    if self and self.bgLayer~=nil then
        self.isShowed=false
        if self.touchEnabledSp then
            self.touchEnabledSp:setPosition(ccp(0,10000))
            self.touchEnabledSp:setVisible(false)
        end
        self.clayer:setPosition(ccp(0,10000))
        -- self:removeFuben()

		--self.touchEnabledSp:removeFromParentAndCleanup(true)
		--self.touchEnabledSp=nil
		
        
        -- if self.touchEnable==false then
        --     self.beforeHideIsShow=false
        -- else
            self.beforeHideIsShow=true
        -- end
        self.touchEnable=false
        self.bgLayer:setVisible(false)
        --[[
        base:setWait()
        if hasAnim==false then
            self.bgLayer:setVisible(false)
            base:cancleWait()
            base:cancleNetWait()
        else
            --local fadeOut=CCFadeOutDownTiles:create(0.5,CCSizeMake(16,12))
            --local function callBack()
                self.bgLayer:stopAllActions()
                self.bgLayer:setVisible(false)
                base:cancleWait()
           -- end
           -- local callFunc=CCCallFunc:create(callBack)
            --local seq=CCSequence:createWithTwoActions(fadeOut,callFunc)
            --self.bgLayer:runAction(seq)
            if base.allShowedCommonDialog==0 then
            
                 if portScene.clayer~=nil then
                    if sceneController.curIndex==0 then
                        portScene:setShow()
                    elseif sceneController.curIndex==1 then
                        mainLandScene:setShow()
                    elseif sceneController.curIndex==2 then
                        worldScene:setShow()
                    end
                    mainUI:setShow()
                end


            end
        end
        ]]
        
    end
    
end

function allianceFubenScene:refresh()
    if self and self.bgLayer and self.isShowed==true then

        if self.isBossFu==true then
            if self.bossRewardLb and self.bossRewardBtn then
                local bcount=allianceFubenVoApi:getAllianceBossRewardCount()
                self.bossRewardLb:setString(getlocal("propInfoNum",{bcount}))
                if tonumber(bcount)>0 then
                    self.bossRewardBtn:stopAllActions()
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
                    self.bossRewardBtn:runAction(repeatForever)
                else
                    self.bossRewardBtn:stopAllActions()
                end
            end
        else

            local chapterCfg=allianceFubenVoApi:getChapterCfg()
            local sectionCfg=allianceFubenVoApi:getSectionCfg()
            local chapter=chapterCfg[self.chapterId]

            local fubenVo=allianceFubenVoApi:getFuben()
            local unlockId=fubenVo.unlockId or 1
            local killNumTab=fubenVo.killCount or {}
            local awardNumTab=fubenVo.rewardCount or {}
            local tankNumTab=fubenVo.tank or {}

            for i=1,chapter.maxNum do
                local fubenId=(self.chapterId-1)*chapter.maxNum+i
                local fuben=sectionCfg[fubenId]

                local tankTotalNum=0
                local tankNum=0
                local tankTab=FormatItem(fuben.tank)
                for k,v in pairs(tankTab) do
                    if v then
                        tankTotalNum=tankTotalNum+v.num
                    end
                end
                local tankFubenTab=tankNumTab[fubenId] or {}
                if tankFubenTab and SizeOfTable(tankFubenTab)>0 then
                    for k,v in pairs(tankFubenTab) do
                        if v and tonumber(v[2]) then
                            tankNum=tankNum+tonumber(v[2])
                        end
                    end
                end

                local isUnlock=false
                if fubenId<=unlockId then
                    isUnlock=true
                end

                local isKill=false
                if tankNum<=0 then
                    isKill=true
                end
                for k,v in pairs(killNumTab) do
                    if tonumber(v)==fubenId then
                        isKill=true
                    end
                end
                -- if tankNum<=0 then
                --     isKill=true
                -- else
                --     isKill=false
                -- end

                local isReward=false
                for k,v in pairs(awardNumTab) do
                    if tonumber(v)==fubenId then
                        isReward=true
                    end
                end

                local fubenSpPosX=fuben.pos[1].x
                local fubenSpPosY=G_VisibleSizeHeight-fuben.pos[1].y
                if fuben.pos[2] then
                    fubenSpPosX=fuben.pos[2].x
                    fubenSpPosY=G_VisibleSizeHeight-fuben.pos[2].y
                end
                local iphone5Space=50
                if G_isIphone5()==true or G_isIphoneX() == true then
                    fubenSpPosY=fubenSpPosY-iphone5Space
                end

                if self.fubenTab[i]==nil then
                    self.fubenTab[i]={}
                end
                


                if self.fubenTab[i].lockSp then
                    if isUnlock==true then
                        self.fubenTab[i].lockSp:setVisible(false)
                    else
                        self.fubenTab[i].lockSp:setVisible(true)
                    end
                end


                

                if isKill==false then

                    if self.fubenTab[i].ccprogress and self.fubenTab[i].ccprogressBg then
                        local percent=(tankNum/tankTotalNum)*100
                        self.fubenTab[i].ccprogressBg:setVisible(true)
                        tolua.cast(self.fubenTab[i].ccprogress,"CCProgressTimer"):setPercentage(percent)               
                    end
                    if self.fubenTab[i].nameLabel then
                        self.fubenTab[i].nameLabel:setString(getlocal(fuben.name))
                    end

                    if self.fubenTab[i].fubenSp then
                        if type(self.fubenTab[i].fubenSp)=="table" then
                            for k,v in pairs(self.fubenTab[i].fubenSp) do

                                v:setPosition(ccp(fuben.pos[k].x,G_VisibleSizeHeight-fuben.pos[k].y))
                                if G_isIphone5()==true or G_isIphoneX()==true then
                                    v:setPosition(ccp(fuben.pos[k].x,G_VisibleSizeHeight-fuben.pos[k].y-iphone5Space))
                                end

                                -- if type(v)=="table" then
                                --     for m,n in pairs(v) do
                                --         n:setVisible(true)
                                --         n:setTouchEnabled(true)
                                --     end
                                -- else
                                    v:setVisible(true)
                                    -- v:setTouchEnabled(true)
                                -- end
                            end
                        else
                            
                            self.fubenTab[i].fubenSp:setVisible(true)
                            self.fubenTab[i].fubenSp:setPosition(ccp(fubenSpPosX,fubenSpPosY))
                        end
                    end

                    if self.fubenTab[i].boxSp then
                        self.fubenTab[i].boxSp:setVisible(false)
                        self.fubenTab[i].boxSp:setPosition(ccp(0,10000))
                    end
                    if self.fubenTab[i].boxOpenSp then
                        self.fubenTab[i].boxOpenSp:setVisible(false)
                        self.fubenTab[i].boxOpenSp:setPosition(ccp(0,10000))
                    end
                else
                    if self.fubenTab[i].ccprogress and self.fubenTab[i].ccprogressBg then
                        self.fubenTab[i].ccprogressBg:setVisible(false)
                        tolua.cast(self.fubenTab[i].ccprogress,"CCProgressTimer"):setVisible(false)
                    end
                    if self.fubenTab[i].nameLabel then
                        self.fubenTab[i].nameLabel:setString(getlocal("alliance_fuben_award_name",{fubenId}))
                    end    

                    if self.fubenTab[i].fubenSp then
                        if type(self.fubenTab[i].fubenSp)=="table" then
                            for k,v in pairs(self.fubenTab[i].fubenSp) do

                                v:setPosition(ccp(0,10000))

                                -- if type(v)=="table" then
                                --     for m,n in pairs(v) do
                                --         n:setVisible(false)
                                --         n:setTouchEnabled(false)
                                --     end
                                -- else
                                    v:setVisible(false)
                                    -- v:setTouchEnabled(false)
                                -- end
                            end
                        else
                            self.fubenTab[i].fubenSp:setVisible(false)
                            self.fubenTab[i].fubenSp:setPosition(ccp(0,10000))
                        end
                    end

                    if isReward==true then
                        if self.fubenTab[i].boxSp then
                            self.fubenTab[i].boxSp:setVisible(false)
                            self.fubenTab[i].boxSp:setPosition(ccp(0,10000))
                        end
                        if self.fubenTab[i].boxOpenSp then
                            self.fubenTab[i].boxOpenSp:setVisible(true)
                            if i==5 then
                                self.fubenTab[i].boxOpenSp:setPosition(ccp(fubenSpPosX,fubenSpPosY-60))
                            else
                                self.fubenTab[i].boxOpenSp:setPosition(ccp(fubenSpPosX,fubenSpPosY))
                            end
                        end
                    else
                        if self.fubenTab[i].boxSp then
                            self.fubenTab[i].boxSp:setVisible(true)
                            if i==5 then
                                self.fubenTab[i].boxSp:setPosition(ccp(fubenSpPosX,fubenSpPosY-60))
                            else
                                self.fubenTab[i].boxSp:setPosition(ccp(fubenSpPosX,fubenSpPosY))
                            end
                        end
                        if self.fubenTab[i].boxOpenSp then
                            self.fubenTab[i].boxOpenSp:setVisible(false)
                            self.fubenTab[i].boxOpenSp:setPosition(ccp(0,10000))
                        end
                        
                    end
                end
            end
        end
    end
end

function allianceFubenScene:tick()
    if self and self.bgLayer and self.isShowed==true then
        if allianceFubenVoApi:getFlag(3)==0 or allianceFubenVoApi:isRefreshData()==true then
            self:refresh()
            allianceFubenVoApi:setFlag(3,1)
        end
    end
end

function allianceFubenScene:close()
	-- self:setHide()
    self:dispose()
end

function allianceFubenScene:dispose()

    G_AllianceDialogTb["allianceFubenScene"]=nil
    if self.touchEnabledSp then
        self.touchEnabledSp:removeFromParentAndCleanup(true)
        self.touchEnabledSp=nil
    end
    -- self:removeFuben()
    self.fubenTab={}
    self.tipIcon=nil
    self.closeBtn=nil
    --[[
    if self.sceneSp then
        self.sceneSp:removeFromParentAndCleanup(true)
    end
    if self.clayer then
        self.clayer:removeFromParentAndCleanup(true)
    end
    ]]
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
    end
    self.sceneSp=nil
    self.clayer=nil
    self.bgLayer=nil
    self.touchArr={}
    self.multTouch=false
    self.firstOldPos=nil
    self.secondOldPos=nil
    --startPos=ccp(0,100)
    --topPos=ccp(0,-100)
    self.startPos=ccp(0,0)
    self.topPos=ccp(0,0)
    self.minScale=0.8
    self.maxScale=1.3
    self.isMoving=false
    self.isZooming=false
    self.autoMoveAddPos=nil
    self.touchEnable=true
    -- self.touchEnable=false
    self.isMoved=false
    self.isShowed=false
    self.isInitFuben=false

	-- self.pointerSp=nil
    self.beforeHideIsShow=false
    -- self.checkPointDialog={}
    self.isClosing=false
    self.fubenRewardSd=nil

    self.isBossFu=false
    self.bossRewardLb=nil
    self.timeSp=nil
    self.timeLb=nil
    self.bossRewardBtn=nil
    self.bossDescTv=nil
end
