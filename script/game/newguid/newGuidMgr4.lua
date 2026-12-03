newGuidMgr = {
    curStep = 1, --当前小步
    curTask = 1, --当前大步
    bgLayer, --透明背景层
    -- bgLayer1, --透明背景层
    panle, --对话框
    arrow, --箭头
    guidLabel, --引导文字
    isGuiding = false,
    selectSp, --选中框
    closeBtn,
    dArrowSp, --倒三角箭头
    isTextGoing = false, --新手引导文字是否动画
    -- fastTickNum=0,
    waitToNext,
    waitFight, -- 等待战斗结果
    doItAlready, -- 已经执行过了需要等待
    stencilPoint, -- 遮盖窗口坐标
    storyMapDialog, -- 初始关卡面板
    path, --配置文件的路径
    bgLayerStory,
    storySp,
    wordLayer, --文字层
    wordLbTb, --文字集合
    storyChildren,
    addImageUrl, --所有加载过的图片的URL
    path, --配置路径

    lastGirlPos = 0, -- 上一次人物站在哪  0=左边 1=右边
}

local step_hc9 = 9
local step_hc17 = 17
local step_hc18 = 18
local step_hc19 = 19
local step_hc20 = 20
local step_hc21 = 21
local step_hc22 = 22
local step_hc23 = 23

local step_hc29 = 29
local step_hc30 = 30
local step_hc31 = 31
local step_hc32 = 32
local step_hc33 = 33
local step_hc34 = 34
local step_hc35 = 35
local step_hc36 = 36

local step_hc40 = 40
local step_hc41 = 41
local step_hc48 = 48
local step_hc49 = 49
local step_hc50 = 50
local step_hc51 = 51
local step_hc52 = 52
local step_hc54 = 54
local step_hc56 = 56
local step_hc57 = 57
local step_hc58 = 58
local step_hc59 = 59
local step_hc60 = 60
local step_hc61 = 61
local step_hc62 = 62
local step_hc63 = 63
local step_hc64 = 64
local step_hc65 = 65
local step_hc66 = 66
local step_hc67 = 67
local step_hc68 = 68
local step_hc69 = 69
local step_hc70 = 70
local step_hc71 = 71
local step_hc72 = 72
local step_hc73 = 73

local nextTb={9, 20, 39, 56, 63} --需要跳过的步骤
local hcTb={10, 11, 12, 15, 16, 23, 26, 27, 28, 42, 43, 44, 46, 47} -- 指引合成
local clkTb={13, 14, 24, 25, 45, 68} -- 指引点击

local endStep = 74

function newGuidMgr:getEndStep()
    return endStep
end

function newGuidMgr:isInTb(step, tb)
    for k,v in pairs(tb) do
        if v==step then
            return true
        end
    end
    return false
end

-- 获取本地存储的新手引导步骤
function newGuidMgr:getLocalStep()
    local dataKey = "newGuide4@"..tostring(playerVoApi:getUid()) .. "@"..tostring(base.curZoneID)
    local localStep = CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    print("slddfjdlsjflsdfj", dataKey, localStep)
    if localStep then
        return tonumber(localStep)
    else
        return nil
    end
end

-- 标记已进入新手引导第4版
function newGuidMgr:setLocalStep(step)
    print("save...........", step)
    if step==step_hc17 then 
        step=step_hc18
    elseif step==step_hc19 or step==step_hc20 or step==step_hc21 or step==step_hc22 then
        step=step_hc31
    elseif step==step_hc29 or step==step_hc30 then
        step=step_hc31
    elseif step==step_hc32 or step==step_hc33 or step==step_hc34 or step==step_hc35 or step==step_hc40 or step==step_hc41 then
        step=step_hc36
    elseif step==step_hc48 or step==step_hc49 then
        step=step_hc50
    elseif step>=step_hc51 then
        step=endStep-1
    end

    self:saveLocalStep(step)
end

function newGuidMgr:saveLocalStep(step)
    local dataKey = "newGuide4@"..tostring(playerVoApi:getUid()) .. "@"..tostring(base.curZoneID)
    CCUserDefault:sharedUserDefault():setStringForKey(dataKey, step)
    CCUserDefault:sharedUserDefault():flush()

    print("save.......", dataKey)
    if (step>step_hc9 and step<step_hc17) or (step>step_hc41 and step<step_hc50) then
        hcgcVoApi:sendCacheData(true)
    end
end

function newGuidMgr:getNewGuideStep(cTask)
    local step
    local localStep = self:getLocalStep()
    print("getLocalNewGuideStep", localStep, cTask)
    if cTask > 0 and localStep == nil  then
        step = endStep
    else
        if localStep == nil then
            step = 1
            self:setLocalStep(step)
            PlayBackGroundEffect(audioCfg.battleGround)
        else
            step = localStep
        end
    end
    return step
end

function newGuidMgr:setCurTask(cTask)
    local step = self:getNewGuideStep(cTask)
    if step == endStep then
        self.isGuiding = false
        playerVoApi:setTutorial(9)
        do return end
    end

    require "luascript/script/config/gameconfig/newGuidCfg4"
    self.path = "luascript/script/config/gameconfig/newGuidCfg4"

    self:setCurStep(step)

    -- if mainUI then
    --     mainUI:pushSmallMenu()
    -- end

    if self:isInTb(step, hcTb)==true then
        hcgcVoApi:showDialog()
    elseif self:isInTb(step, clkTb)==true then
        hcgcVoApi:showDialog()
    end

    self:showGuid()
end

function newGuidMgr:isInHCStep()
    return self:isInTb(self.curStep, hcTb)
end

function newGuidMgr:isInCLKStep()
    return self:isInTb(self.curStep, clkTb)
end

function newGuidMgr:setCurStep(cStep)
    self.curStep = cStep
    local guidCfg = self:getGuidCfg()
    if guidCfg and guidCfg.portFocus ~= nil then
        local mapScale = 1
        if portScene and portScene.sceneSp then
            mapScale = portScene.sceneSp:getScale()
        end
        portScene:focus(G_VisibleSizeWidth/2 + guidCfg.portFocus.x * mapScale, G_VisibleSizeHeight/2 + guidCfg.portFocus.y * mapScale)
    end
end

function newGuidMgr:flagStep()
    self:setLocalStep(self.curStep)
end

function newGuidMgr:getCurStep()
    return self.curStep
end

-- 复原
function newGuidMgr:checkFYBtn()
    -- if self.curStep>step_hc9 and self.curStep<endStep then
    --     local function closeHandler()
    --         self:close()
    --     end
    --     if self.refreshBtn==nil then
    --         self.refreshBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW, G_SH), "", "td_sel_ui_closeBtn1.png", "td_sel_ui_closeBtn2.png", closeHandler, {anchorCcp=ccp(1,1), childNum=10})
    --     end
    -- else
    --     if self.refreshBtn~=nil then
    --         self.refreshBtn:removeFromParentAndCleanup(true)
    --         self.refreshBtn=nil
    --     end
    -- end
end

function newGuidMgr:showGuid()
    G_ap("boatImage/newUI2/newGuide/newGuideImage3")
    G_ap("public/player/createRoleImage")
    if self.handlerSp then
        self.handlerSp:stopAllActions()
        self.handlerSp:removeFromParentAndCleanup(true)
        self.handlerSp=nil
    end

    if self.kuangSp then
        self.kuangSp:stopAllActions()
        self.kuangSp:removeFromParentAndCleanup(true)
        self.kuangSp=nil
    end

    print("self.curStep=", self.curStep)
    self.isGuiding = true

    local guidCfg = self:getGuidCfg()

    if guidCfg.move==true then

        if self.panle ~= nil then
            self.panle:stopAllActions()
            self.panle:setVisible(false)
        end

        if self.arrow then
            self.arrow:stopAllActions()
            self.arrow = tolua.cast(self.arrow, "CCNode")
            self.arrow:setVisible(true)
            self.arrow:setOpacity(0)
        end

        if self.bgLayer then
            self.bgLayer:setNoSallowArea(CCRect(-1000, -1000, 9000, 9000))
        end
        self:showQuan(false)-- 显示操作需要圆圈
        do return end
    elseif guidCfg.clkCellTb~=nil then
        local clkId=guidCfg.clkCellTb[1]
        local bkgX,bkgY,bkgW,bkgH,cw,hNum,lNum=hcgcVoApi:getDragCellData()
        local j,i=hcgcVoApi:getHLById(clkId)
        local cx=(j-1)*cw
        local cy=(i-1)*cw
        local sx=cx+bkgX
        local sy=bkgY-bkgH+cy
        if guidCfg.hideQuan==nil then
            guidCfg.clickRect=CCRectMake(sx, sy, cw, cw)
            guidCfg.hideQuan=true
        end
    end

    if self.bgLayer == nil then
        local function tmpFunc()
            print("fjdslfjfldsjfldfsjfl", self.curStep, self:getGuidCfg())
            if self.curStep == nil or self:getGuidCfg() == nil then
                do return end
            end
            print("self.curStep", self.curStep, "clickToNext=", self:getGuidCfg().clickToNext)
            if self:getGuidCfg().clickToNext == true then --点击屏幕跳入下一步
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                self:toNextStep()
            end
        end
        self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), tmpFunc)
        self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:setPosition(ccp(G_VisibleSize.width / 2, G_VisibleSize.height / 2))
        self.bgLayer:setContentSize(CCSizeMake(G_VisibleSize.width, G_VisibleSize.height))
        self.bgLayer:setTouchPriority(-320)
        sceneGame:addChild(self.bgLayer, 8)
    end
    
    self.bgLayer:setOpacity(0)
    self:checkFYBtn()
    
    if guidCfg.chapterId ~= nil then -- 显示章节动画
        local function chapterCallBack()
            self:toNextStep()
        end
        self:showChapterAction({chapterId = guidCfg.chapterId, bgLayerNum = 4, callBack = chapterCallBack, parent = self.bgLayer, actionType = guidCfg.actionType})
    else
        
        if guidCfg.clickRect ~= nil then
            if guidCfg.showKuang then
                self:showQuan(false)
                self.kuangSp=G_addScale9Sp(self.bgLayer, ccp(guidCfg.clickRect:getMinX(), guidCfg.clickRect:getMinY()), "guide_res.png", CCRect(28,28,1,1), CCSizeMake(guidCfg.clickRect.size.width,guidCfg.clickRect.size.height), {anchorCcp=ccp(0.5,0.5)} )
            else
                self.bgLayer:setNoSallowArea(guidCfg.clickRect) -- 设置可点击区域，响应点击事件区域
                self:showQuan(true)-- 显示操作需要圆圈
            end
        else
            self.bgLayer:setNoSallowArea(CCRect(-1000, -1000, 1, 1))
            self:showQuan(false)-- 显示操作需要圆圈
        end

        if guidCfg.hideQuan then
            self:showQuan(false)
        end
        
        if guidCfg.hasPanle == true then --新手引导面板
            self:showPanle()
            self.panle = tolua.cast(self.panle, "CCNode")
            self.panle:setVisible(true)
        else
            if self.panle ~= nil then
                self.panle:stopAllActions()
                self.panle:setVisible(false) --对话框
            end
        end
        
        -- 指示箭头
        if self.arrow == nil then --箭头
            self.arrow = CCSprite:createWithSpriteFrameName("guideHelperArrow.png")
            self.arrow:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(self.arrow, 5)
        else
            self.arrow:stopAllActions()
        end
        
        if guidCfg.arrowPos == nil then
            self.arrow = tolua.cast(self.arrow, "CCNode")
            self.arrow:setVisible(false)
        else
            self.arrow = tolua.cast(self.arrow, "CCNode")
            self.arrow:setVisible(true)
            self.arrow:setOpacity(0)
        end
        
        if self.arrow ~= nil and guidCfg.arrowPos ~= nil then
            self.arrow:setPosition(guidCfg.arrowPos)
            if guidCfg.arrowDirect == 1 then --下
                self.arrow:setRotation(0)
            elseif guidCfg.arrowDirect == 2 then --上
                self.arrow:setRotation(180)
            elseif guidCfg.arrowDirect == 3 then --右上
                self.arrow:setRotation(-135)
            elseif guidCfg.arrowDirect == 4 then --从右往左动
                self.arrow:setRotation(90)
            elseif guidCfg.arrowDirect == 5 then -- 水平（从左往右）
                self.arrow:setRotation(-90)
            elseif guidCfg.arrowDirect == 6 then --左上
                self.arrow:setRotation(135)
            end
            
            local function showArrowAction()
                local aimPos
                if guidCfg.arrowDirect == 1 then --下
                    aimPos = ccp(guidCfg.arrowPos.x, guidCfg.arrowPos.y - 100 / 2)
                elseif guidCfg.arrowDirect == 2 then --上
                    aimPos = ccp(guidCfg.arrowPos.x, guidCfg.arrowPos.y + 100 / 2)
                elseif guidCfg.arrowDirect == 3 then --右上
                    aimPos = ccp(guidCfg.arrowPos.x + 80 / 2, guidCfg.arrowPos.y + 80 / 2)
                elseif guidCfg.arrowDirect == 4 then --从右往左动
                    aimPos = ccp(guidCfg.arrowPos.x - 50, guidCfg.arrowPos.y)
                elseif guidCfg.arrowDirect == 5 then -- 水平（从左往右）
                    aimPos = ccp(guidCfg.arrowPos.x + 50, guidCfg.arrowPos.y)
                elseif guidCfg.arrowDirect == 6 then --左上
                    aimPos = ccp(guidCfg.arrowPos.x - 80 / 2, guidCfg.arrowPos.y + 80 / 2)
                end
                local mvTo = CCMoveTo:create(0.35, aimPos)
                local mvBack = CCMoveTo:create(0.35, guidCfg.arrowPos)
                local seq = CCSequence:createWithTwoActions(mvTo, mvBack)
                self.arrow:runAction(CCRepeatForever:create(seq))
            end
            local fadeIn = CCFadeIn:create(0.1)
            local ffunc = CCCallFuncN:create(showArrowAction)
            local fseq = CCSequence:createWithTwoActions(fadeIn, ffunc)
            self.arrow:runAction(fseq)
        end
        
        if guidCfg.bigBtn then
            self:showBigBtn(guidCfg.bigBtn, guidCfg.bigBtnText)
        end
    end
end

--theId 第几关
function newGuidMgr:allFight(theId)
    print("jflsjfldsfj", self.waitFight)
    if self.waitFight == true then
        do
            return
        end
    end
    print("设置战力最大~~~")
    self.waitFight = true
    
    local type = 3
    local maxTb, heroTb = tankVoApi:getBestTanks(type)
    for k, v in pairs(maxTb) do
        
        local tnum = v[2]
        if self.curStep == 2 or self.curStep == 5 or self.curStep == 15 then
            tnum = 1
        end
        tankVoApi:setTanksByType(type, k, v[1], tnum)--type,id,tid,num
    end
    
    for k, v in pairs(heroTb) do
        heroVoApi:setTroopsByPos(k, v, type)
    end
    
    local tab = tankVoApi:getTanksTbByType(3)

    local retTb = {}
    for kk = 1, 6 do
        if tab[kk] ~= nil then
            retTb[kk] = tab[kk]
        else
            retTb[kk] = {}
        end
    end
    
    local t1 = {}
    local hTb = nil
    if heroVoApi:isHaveTroops() then
        hTb = heroVoApi:getMachiningHeroList(retTb)
    end
    t1 = {defender = theId, fleetinfo = retTb, hero = hTb}
    if newGuidMgr:isNewGuiding() == true then
        t1.isTutorial = 1
    end
    
    local function serverResponse(fn, data)
        G_cancleLoginLoading()
        local cresult, retTb = base:checkServerData(data)
        self.waitFight = nil
        if cresult == true then
            if newGuidMgr:isNewGuiding() == true then
                print("新手引导：点击关卡图标后获取最大战力战斗结果")
                newGuidMgr:toNextStep()
            end
            battleScene:initData(retTb)
        end
    end
    G_showLoginLoading()
    socketHelper:startBattleForNPC(t1, serverResponse)-- 开始战斗
end

-- 合成新手某一步特殊处理，61之后临时加了一步
function newGuidMgr:moveQuan()
    if self.arrow ~= nil then -- 指示箭头
        self.arrow:stopAllActions()
        self.arrow:setVisible(false)
    end
    self.quan:setPositionX(G_getPx(self.quan)+G_SW*0.5)
    self.quan_out:setPositionX(G_getPx(self.quan_out)+G_SW*0.5)
    self.bgLayer:setNoSallowArea(CCRectMake(G_SW*0.75-70,-20,150,150))
end

function newGuidMgr:showStoryPicture(callBack)

    local storyLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    storyLayer:setContentSize(G_VisibleSize)
    storyLayer:setAnchorPoint(ccp(0, 0))
    storyLayer:setPosition(0, 0)
    storyLayer:setTouchPriority(-321)
    self.bgLayer:addChild(storyLayer, 10)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bgSp = CCSprite:create("boatImage/newUI2/newGuide/newjpg/guide3_story_3.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bgSp:setAnchorPoint(ccp(0, 0))
    bgSp:setPosition(0, 0)
    bgSp:setOpacity(0)
    if G_VisibleSizeHeight > bgSp:getContentSize().height then
        bgSp:setScaleY(G_VisibleSizeHeight / bgSp:getContentSize().height)
    end
    storyLayer:addChild(bgSp, 1)

    local function toNextHandler()

        if storyLayer then
            storyLayer:removeFromParentAndCleanup(true)
            storyLayer = nil
        end

        G_rj("boatImage/newUI2/newGuide/newjpg/guide3_story_3.jpg")

        if callBack then
            callBack()
        end
    end
    local toNextFunc = CCCallFunc:create(toNextHandler)
    bgSp:runAction(G_getActionSequence({CCFadeIn:create(0.3),CCDelayTime:create(1),CCFadeOut:create(0.3),toNextFunc}))
end

function newGuidMgr:toNextStep(nextId, data)
    -- 只要执行到下一步就不再等待
    self.waitToNext = false
    
    if self.bgLayer ~= nil then
        self.bgLayer:setNoSallowArea(CCRect(-1000, -1000, 1, 1))
    end
    
    -- 标记上一步的动作
    self:flagStep()


    print("新手引导下一步~~~~~~", self.curStep, nextId, playerVoApi:getTutorial())
    if nextId ~= nil then
        if nextId == self.curStep then
            do return end
        end
        self.curStep = nextId
    else
        self.curStep = self:getGuidCfg().toStepId
    end
    
    print("self.curStep", self.curStep, playerVoApi:getTutorial())
    if self.curStep == endStep then -- 新手引导执行完成
        print("新手引导执行完成!!!!!!!")
        -- G_movgaTrackCompletedTutorialEvent()
        -- statisticsHelper:tutorial(endStep, endStep - 1)
        -- playerVoApi:setTutorial(9)
        self:endNewGuid()
        -- if (G_curPlatName() == "9005002" and G_Version >= 12) or G_curPlatName() == "9005047" then
        -- else
        --     local tmpTb = {}
        --     tmpTb["action"] = "newPlayerGuidEnd"
        --     local cjson = G_Json.encode(tmpTb)
        --     G_accessCPlusFunction(cjson)
        -- end
        do return end
    end
    
    statisticsHelper:tutorial(self.curStep, self.curStep - 1)
    self:showGuid()
    
    local guidCfg = self:getGuidCfg()
    if guidCfg.portFocus then
        local delayTime = 0.3
        local mapScale = 1
        if portScene and portScene.sceneSp then
            mapScale = portScene.sceneSp:getScale()
        end
        local moveTo = CCMoveTo:create(delayTime, ccp(G_VisibleSizeWidth/2 + guidCfg.portFocus.x * mapScale, G_VisibleSizeHeight/2 + guidCfg.portFocus.y * mapScale))
        local function doNext()
            portScene:checkBound()
        end
        local fun = CCCallFunc:create(doNext)
        local seq = CCSequence:createWithTwoActions(moveTo, fun)
        if portScene.clayer ~= nil then
            portScene.clayer:runAction(seq)
        end
    end
end

function newGuidMgr:setHide()
    if self.panle ~= nil then
        self.panle:stopAllActions()
        self.panle:setVisible(false) --对话框
    end
    
    if self.arrow ~= nil then -- 指示箭头
        self.arrow:stopAllActions()
        self.arrow:setVisible(false)
    end
    
    if self.quan ~= nil then
        self.quan:setVisible(false)
    end
    if self.quan_out ~= nil then
        self.quan_out:setVisible(false)
    end
end

function newGuidMgr:setHide2()
    if self.panle ~= nil then
        self.panle:setVisible(false) --对话框
    end
    
    if self.arrow ~= nil then -- 指示箭头
        self.arrow:setVisible(false)
    end
    
    if self.quan ~= nil then
        self.quan:setVisible(false)
    end
    if self.quan_out ~= nil then
        self.quan_out:setVisible(false)
    end
end

function newGuidMgr:setShow()
    print("hide....", self.panle)
    if self.panle ~= nil then
        self.panle:setVisible(true) --对话框
    end
    
    if self.arrow ~= nil then -- 指示箭头
        self.arrow:setVisible(true)
    end
    
    if self.quan ~= nil then
        self.quan:setVisible(true)
    end
    if self.quan_out ~= nil then
        self.quan_out:setVisible(true)
    end
end

function newGuidMgr:showQuan(show)
    local function addQuanEff()
        local item1 = CCSprite:createWithSpriteFrameName("wGuideFlicker_r2.png")
        item1:setAnchorPoint(ccp(0.5,0.5))
        item1:setPosition(getCenterPoint(self.quan))
        self.quan:addChild(item1)
        local acRotate = CCRotateBy:create(3,180)
        local acForever = CCRepeatForever:create(acRotate)
        item1:runAction(acForever)

        local item2 = CCSprite:createWithSpriteFrameName("wGuideFlicker_tri.png")
        item2:setAnchorPoint(ccp(0.5,0.5))
        item2:setPosition(getCenterPoint(self.quan))
        self.quan:addChild(item2)
        local scaleTo21=CCScaleTo:create(0.5, 0.7);
        local scaleTo22=CCScaleTo:create(0.5, 1);
        local acArr2=CCArray:create()
        acArr2:addObject(scaleTo21)
        acArr2:addObject(scaleTo22)
        local seq2=CCSequence:create(acArr2)
        local acForever2 = CCRepeatForever:create(seq2)
        item2:runAction(acForever2)

        local item3 = CCSprite:createWithSpriteFrameName("wGuideFlicker_inR.png")
        item3:setAnchorPoint(ccp(0.5,0.5))
        item3:setPosition(getCenterPoint(self.quan))
        self.quan:addChild(item3)
        local scaleTo31=CCScaleTo:create(0.5, 0.6);
        local scaleTo32=CCScaleTo:create(0.5, 1.1);
        local acArr3=CCArray:create()
        acArr3:addObject(scaleTo31)
        acArr3:addObject(scaleTo32)
        local seq3=CCSequence:create(acArr3)
        local acForever3 = CCRepeatForever:create(seq3)
        item3:runAction(acForever3)

        local item4 = CCSprite:createWithSpriteFrameName("wGuideFlicker_r1.png")
        item4:setAnchorPoint(ccp(0.5,0.5))
        item4:setPosition(getCenterPoint(self.quan))
        self.quan:addChild(item4)
        local scaleTo41=CCScaleTo:create(1, 0.6);
        local scaleTo42=CCScaleTo:create(0, 3);
        local fade40 = CCFadeTo:create(0,0)
        local fade41 = CCFadeTo:create(0.5,255)
        local fade42 = CCFadeTo:create(0.5,0)
        local acArr41=CCArray:create()
        acArr41:addObject(scaleTo41)
        acArr41:addObject(scaleTo42)
        local seq41=CCSequence:create(acArr41)
        local acArr42=CCArray:create()
        acArr42:addObject(fade40)
        acArr42:addObject(fade41)
        acArr42:addObject(fade42)
        local seq42=CCSequence:create(acArr42)
        local acForever41 = CCRepeatForever:create(seq41)
        local acForever42 = CCRepeatForever:create(seq42)
        item4:runAction(acForever41)
        item4:runAction(acForever42)

        local item5 = CCSprite:createWithSpriteFrameName("wGuideFlicker_in.png")
        item5:setAnchorPoint(ccp(0.5,0.5))
        item5:setPosition(getCenterPoint(self.quan))
        self.quan:addChild(item5)
        local scaleTo51=CCScaleTo:create(0.5, 1.5);
        local scaleTo52=CCScaleTo:create(0.5, 1);
        local fade50 = CCFadeTo:create(0,0)
        local fade51 = CCFadeTo:create(0.5,255)
        local fade52 = CCFadeTo:create(0.5,0)
        local acArr51=CCArray:create()
        acArr51:addObject(scaleTo51)
        acArr51:addObject(scaleTo52)
        local seq51=CCSequence:create(acArr51)
        local acArr52=CCArray:create()
        acArr52:addObject(fade50)
        acArr52:addObject(fade51)
        acArr52:addObject(fade52)
        local seq52=CCSequence:create(acArr52)
        local acForever51 = CCRepeatForever:create(seq51)
        local acForever52 = CCRepeatForever:create(seq52)
        item5:runAction(acForever51)
        item5:runAction(acForever52)

        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_SRC_ALPHA
        blendFunc.dst=GL_ONE
        item1:setBlendFunc(blendFunc)
        item2:setBlendFunc(blendFunc)
        item3:setBlendFunc(blendFunc)
        item4:setBlendFunc(blendFunc)
        item5:setBlendFunc(blendFunc)

        local item6 = CCSprite:createWithSpriteFrameName("wGuideFlicker_in.png")
        item6:setAnchorPoint(ccp(0.5,0.5))
        item6:setPosition(getCenterPoint(self.quan))
        self.quan:addChild(item6)
        item6:setOpacity(0)


        local function playEff()
            G_addOneEff(item6, getCenterPoint(item6), 28, "wGuideGlow_",{isRemove=true,isOne=true,startIdx=9,scale=1,delay=1/30,isblend=true,isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})--&&
        end
        local callFuncPlay=CCCallFunc:create(playEff)
        local delayPlay1=CCDelayTime:create(0.3)
        local delayPlay2=CCDelayTime:create(0.7)
        local acArrPlay=CCArray:create()
        acArrPlay:addObject(delayPlay1)
        acArrPlay:addObject(callFuncPlay)
        acArrPlay:addObject(delayPlay2)
        local seqPlay=CCSequence:create(acArrPlay)
        local acForeverPlay = CCRepeatForever:create(seqPlay)
        item6:runAction(acForeverPlay)
    end
    if show then
        local oldGuidCfg = self:getGuidCfg()
        local guidCfg = oldGuidCfg--G_clone(oldGuidCfg)
        
        if self.quan_out == nil then
            self.quan_out = CCSprite:createWithSpriteFrameName("guideHelperSelectSp_out.png")
            self.quan_out:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(self.quan_out, 6)
            self.quan_out:setPosition(0, 0)
            self.quan_out:setOpacity(0)
        end
        
        if self.quan == nil then
            self.quan = CCSprite:createWithSpriteFrameName("guideHelperSelectSp_in.png")
            self.quan:setAnchorPoint(ccp(0.5, 0.5))
            self.bgLayer:addChild(self.quan, 6)
            self.quan:setPosition(0, 0)
            self.quan:setOpacity(0)
            addQuanEff()
        end
        
        local hengLineMoveY = guidCfg.clickRect:getMinY() + guidCfg.clickRect.size.height / 2
        local shuLineMoveX = guidCfg.clickRect:getMinX() + guidCfg.clickRect.size.width / 2
        
        local xs = (guidCfg.clickRect.size.width - 30) / self.quan:getContentSize().width
        local ys = (guidCfg.clickRect.size.height - 30) / self.quan:getContentSize().height
        local scale = 1
        if xs > ys then
            scale = ys
        else
            scale = xs
        end
        
        self.quan:stopAllActions()
        local fadeIn = CCFadeIn:create(0.2)
        local moveTo = CCMoveTo:create(0.2, CCPointMake(shuLineMoveX, hengLineMoveY))
        local scaleTo = CCScaleTo:create(0.2, scale)
        local arr = CCArray:create()
        -- if self.quan:getOpacity() == 0 then
        --     arr:addObject(fadeIn)
        -- end
        arr:addObject(moveTo)
        arr:addObject(scaleTo)
        local seq = CCSpawn:create(arr)
        self.quan:runAction(seq)

        
        
        -- self.quan_out:stopAllActions()
        -- local fadeIn1 = CCFadeIn:create(0.2)
        -- local moveTo1 = CCMoveTo:create(0.2, CCPointMake(shuLineMoveX, hengLineMoveY))
        -- local scaleTo1 = CCScaleTo:create(0.2, scale)
        -- local arr2 = CCArray:create()
        -- if self.quan_out:getOpacity() == 0 then
        --     arr2:addObject(fadeIn1)
        -- end
        -- arr2:addObject(moveTo1)
        -- arr2:addObject(scaleTo1)
        -- local seq2 = CCSpawn:create(arr2)
        -- self.quan_out:runAction(seq2)
        
        -- local rotate = CCRotateBy:create(1, 90)
        -- local repeatRotate = CCRepeatForever:create(rotate)
        -- self.quan:runAction(repeatRotate)
        
        -- local scaleto = CCScaleTo:create(0.5, scale - 0.1, scale - 0.1)
        -- local scaleBack = CCScaleTo:create(0.5, scale + 0.1, scale + 0.1)
        -- local seq = CCSequence:createWithTwoActions(scaleto, scaleBack)
        -- local repeatRotate = CCRepeatForever:create(seq)
        -- self.quan_out:runAction(repeatRotate)
    else
        if self.quan ~= nil then
            self.quan:stopAllActions()
            self.quan:removeFromParentAndCleanup(true)
            self.quan = nil
        end
        if self.quan_out ~= nil then
            self.quan_out:stopAllActions()
            self.quan_out:removeFromParentAndCleanup(true)
            self.quan_out = nil
        end
        
    end
    
end

function newGuidMgr:showPanle()
    
    local guidCfg = self:getGuidCfg()
    if self.panle == nil then
        self.panle = CCNode:create()
        
        self.gn = CCSprite:createWithSpriteFrameName("guide3_hero_man"..(guidCfg.girlId or 1)..".png") --姑娘
        self.gn:setAnchorPoint(ccp(0, 0))
        self.gn:setPosition(ccp(0, 0))
        self.gn:setScale(420 / self.gn:getContentSize().height)
        self.panle:addChild(self.gn, 2)
        
        self.headerSprie = LuaCCSprite:createWithSpriteFrameName("guide3_panel_bg.png", function()end)--对话背景
        self.headerSprie:ignoreAnchorPointForPosition(false);
        self.headerSprie:setAnchorPoint(ccp(0, 0));
        self.headerSprie:setTouchPriority(0)
        self.panle:addChild(self.headerSprie, 1)

        self.guidNameLabel = GetTTFLabelWrap("", G_getLS(24, 20), CCSizeMake(375, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        self.guidNameLabel:setAnchorPoint(ccp(0, 0.5))
        self.guidNameLabel:setPosition(200, self.headerSprie:getContentSize().height - 20)
        self.headerSprie:addChild(self.guidNameLabel)
        
        self.guidLabel = GetTTFLabelWrap("", 20, CCSize(320, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        self.guidLabel:setAnchorPoint(ccp(0, 1))
        self.guidLabel:setPosition(ccp(235, self.headerSprie:getContentSize().height - 45))
        self.guidLabel:setColor(G_littleBtnColor)
        self.headerSprie:addChild(self.guidLabel) --添加文本框
        
        ----以下面板上的倒三角----
        self.dArrowSp = CCSprite:createWithSpriteFrameName("guide3_next_btn.png")
        self.dArrowSp:setAnchorPoint(ccp(1, 0))
        self.dArrowSp:setPosition(ccp(self.headerSprie:getContentSize().width - 10, 10))
        self.dArrowSp:setOpacity(150)
        self.panle:addChild(self.dArrowSp, 2)
        
        local repeatForever = CCRepeatForever:create(G_getActionSequence({CCFadeTo:create(0.5, 255), CCFadeTo:create(0.5, 150)}))
        self.dArrowSp:runAction(repeatForever)
        ----以上面板上的倒三角----
        local function closeBtnHandler()
            --退出新手引导操作
            if self:getGuidCfg().hasCloseBtn ~= true then
                do return end
            end
            print("点击跳过按钮~~~")
            
            local function callBack()
                if self.bigBtnMenu ~= nil then
                    self.bigBtnMenu:removeFromParentAndCleanup(true)
                    self.bigBtnMenu = nil
                end
                
                local function skipServerHandler(fn, data)
                    if base:checkServerData(data) == true then
                        for k, v in pairs(base.commonDialogOpened_WeakTb) do
                            v:close()
                        end
                        storyScene:close()
                        -- 倒数第二步了 直接结束
                        if self.curStep == (endStep - 1) then
                            self:endNewGuid()
                        else
                            self.curStep = endStep - 1
                            self:showGuid()
                            statisticsHelper:tutorial(24, self.curStep)
                        end
                    end
                end
                socketHelper:skipNewGuid(skipServerHandler)
            end
            
            local function cancleCallBack()
                
            end
            PlayEffect(audioCfg.mouseClick)
            smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), callBack, getlocal("dialog_title_prompt"), getlocal("guide_skip_prompt"), nil, 100, nil, nil, cancleCallBack)
        end
        self.closeBtn = LuaCCSprite:createWithSpriteFrameName("guide3_close_btn.png", closeBtnHandler)
        self.closeBtn:setPosition(self.headerSprie:getContentSize().width - self.closeBtn:getContentSize().width / 2 - 10, self.headerSprie:getContentSize().height - 20)
        self.closeBtn:setTouchPriority(-321)
        self.headerSprie:addChild(self.closeBtn)
        
        self.bgLayer:addChild(self.panle, 4)
    end
    
    if self.headerSprie ~= nil then
        self.headerSprie:stopAllActions()
        self.headerSprie:setOpacity(0)
    end
    
    local fontPosFlag = 0 -- 文字位置需要变换
    if self.gn ~= nil then
        self.gn:stopAllActions()
        -- 第一步忽略
        if self.curStep > 1 then
            -- 判断人物图片是否更换
            if self:getGuidCfg(self.curStep - 1).girlId ~= guidCfg.girlId then
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("guide3_hero_man"..(guidCfg.girlId or 1)..".png")
                self.gn:setDisplayFrame(frame)
                self.gn:setScale(420 / self.gn:getContentSize().height)
            end
            -- 判断人物位置是否更换
            if self.lastGirlPos ~= guidCfg.girldPos then
                self.lastGirlPos = guidCfg.girldPos
                if guidCfg.girldPos == 1 then -- 右侧
                    fontPosFlag = 1
                    self.gn:setFlipX(true)
                    self.gn:setAnchorPoint(ccp(1, 0))
                    self.gn:setPosition(self.headerSprie:getContentSize().width, 0)
                else
                    self.gn:setFlipX(false)
                    self.gn:setAnchorPoint(ccp(0, 0))
                    self.gn:setPosition(0, 0)
                end
            end 
        end
        if guidCfg.showGirl ~= nil and guidCfg.showGirl == false then
            self.gn = tolua.cast(self.gn, "CCNode")
            self.gn:setVisible(false)
        else
            self.gn = tolua.cast(self.gn, "CCNode")
            self.gn:setVisible(true)
            self.gn:setOpacity(0)
        end
    end

    if self.guidNameLabel then
        self.guidNameLabel:setString(getlocal("newGuide3_person_name"..(guidCfg.girlId or 1)))
        self.guidNameLabel:stopAllActions()
        self.guidNameLabel:setOpacity(0)

        if fontPosFlag == 1 then
            self.guidNameLabel:setAnchorPoint(ccp(1, 0.5))
            self.guidNameLabel:setPositionX(self.headerSprie:getContentSize().width - self.gn:getContentSize().width*self.gn:getScale() - 10)
        else
            self.guidNameLabel:setAnchorPoint(ccp(0, 0.5))
            self.guidNameLabel:setPositionX(self.gn:getContentSize().width*self.gn:getScale() + 10)
        end
    end
    
    local addX=0
    if self.pidSp then
        self.pidSp:removeFromParentAndCleanup(true)
        self.pidSp=nil
    end
    local showCfg=mergeFactoryCfg.guideList[self.curStep]
    if showCfg and showCfg.showPid then
        addX=80
        G_ap("public/hcgc/hggc_icon")
        self.pidSp=G_addSp(self.headerSprie, ccp(fontPosFlag == 1 and 50 or 220, 60), "hcgc_icon_"..showCfg.showPid..".png", {anchorCcp=ccp(0.5,0), childNum=10})
    end

    if self.guidLabel ~= nil then

        self.guidLabel:setString(getlocal("newguide5_tip_"..self.curStep))
        self.guidLabel:stopAllActions()
        self.guidLabel:setOpacity(0)
        self.isTextGoing = false

        if fontPosFlag == 1 then
            self.guidLabel:setAnchorPoint(ccp(1, 1))
            self.guidLabel:setPositionX(addX+self.headerSprie:getContentSize().width - self.gn:getContentSize().width*self.gn:getScale() - 66)
        else
            self.guidLabel:setAnchorPoint(ccp(0, 1))
            self.guidLabel:setPositionX(addX+self.gn:getContentSize().width*self.gn:getScale() + 10)
        end
    end

    if self.dArrowSp ~= nil then
        self.dArrowSp = tolua.cast(self.dArrowSp, "CCNode")
        if guidCfg.clickToNext == true then
            self.dArrowSp:setVisible(true)
            self.dArrowSp:setOpacity(0)
        else
            self.dArrowSp:setVisible(false)
        end

        if fontPosFlag == 1 then
            self.dArrowSp:setPositionX(self.headerSprie:getContentSize().width - self.gn:getContentSize().width*self.gn:getScale() - 10)
        else
            self.dArrowSp:setPositionX(self.headerSprie:getContentSize().width - 10)
        end
    end
    
    -- 旧版关闭按钮
    if guidCfg.hasCloseBtn == true then --面板上的关闭按钮
        self.closeBtn:setVisible(true)
        self.closeBtn:stopAllActions()
        self.closeBtn:setOpacity(0)

        if fontPosFlag == 1 then
            self.closeBtn:setPositionX(self.headerSprie:getContentSize().width  - self.gn:getContentSize().width*self.gn:getScale() - self.closeBtn:getContentSize().width / 2 - 10)
        else
            self.closeBtn:setPositionX(self.headerSprie:getContentSize().width - self.closeBtn:getContentSize().width / 2 - 10)
        end
    else
        self.closeBtn:setVisible(false)
    end
    
    self.panle:setPosition(guidCfg.panlePos.x, guidCfg.panlePos.y)
    self.panle:stopAllActions()
    
    local function showP()
        
        -- 需要点击屏幕执行下一步时等待6秒自动跳转
        -- if self:getGuidCfg().clickToNext == true and self.curStep ~= 1 then
        --     local delay = CCDelayTime:create(6)
        --     local function clickTmpFun()
        --         if self.waitToNext == true then
        --             self.bgLayer:stopAllActions()
        --             self:toNextStep()
        --         end
        --     end
        --     local nextFun = CCCallFuncN:create(clickTmpFun)
        --     local seq = CCSequence:createWithTwoActions(delay, nextFun)
        --     self.waitToNext = true
        --     self.bgLayer:runAction(seq)
        -- end
        
        if self.headerSprie ~= nil then
            local fadeIn = CCFadeIn:create(0.1)
            self.headerSprie:runAction(fadeIn)
        end
        
        if self.gn ~= nil and (guidCfg.showGirl == nil or guidCfg.showGirl == true)then
            local fadeIn = CCFadeIn:create(0.1)
            self.gn:runAction(fadeIn)
        end
        
        if self.dArrowSp ~= nil and guidCfg.clickToNext == true then
            local fadeIn = CCFadeIn:create(0.1)
            self.dArrowSp:runAction(fadeIn)
        end

        if self.guidNameLabel ~= nil then
            local fadeIn = CCFadeIn:create(0.1)
            self.guidNameLabel:runAction(fadeIn)
        end
        
        if self.guidLabel ~= nil then
            local function callBack()
                self.isTextGoing = true
            end
            local fadeIn = CCFadeIn:create(0.1)
            local ffunc = CCCallFuncN:create(callBack)
            local seq = CCSequence:createWithTwoActions(fadeIn, ffunc)
            self.guidLabel:runAction(seq)
        end
        
        if self.closeBtn ~= nil and self.closeBtn:isVisible() == true then
            local fadeIn = CCFadeIn:create(0.1)
            self.closeBtn:runAction(fadeIn)
        end
    end
    local delay = CCDelayTime:create(guidCfg.delayTime == nil and 0.1 or guidCfg.delayTime)
    local ffunc = CCCallFuncN:create(showP)
    local fseq = CCSequence:createWithTwoActions(delay, ffunc)
    self.panle:runAction(fseq)
end

-- 显示大按钮
function newGuidMgr:showBigBtn(btnId, btnText)
    
    if self.bigBtnMenu ~= nil then
        self.bigBtnMenu:removeFromParentAndCleanup(true)
        self.bigBtnMenu = nil
    end

    self.bigBtnMenu = CCMenu:create()
    self.bigBtnMenu:setPosition(0, 0)
    self.bigBtnMenu:setTouchPriority(-321)
    self.headerSprie:addChild(self.bigBtnMenu, 10)
    
    local function btnHandler()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        if self.bigBtnMenu ~= nil then
            self.bigBtnMenu:removeFromParentAndCleanup(true)
            self.bigBtnMenu = nil
        end
        
        self:toNextStep()
    end
    
    local bigBtnItem = GetButtonItem6("guide3_selectBtn_1.png", btnHandler, getlocal(btnText), G_getLS(22, 18))
    bigBtnItem:setAnchorPoint(ccp(0, 0))
    bigBtnItem:setPosition(15 + bigBtnItem:getContentSize().width + 50, 20)
    bigBtnItem:setOpacity(0)
    self.bigBtnMenu:addChild(bigBtnItem)

    bigBtnItem:runAction(G_getActionSequence({CCDelayTime:create(self:getGuidCfg().delayTime or 0.1), CCFadeIn:create(0.15)}))
    self:showBtnQuan(bigBtnItem)

end

function newGuidMgr:showBtnQuan(parent)
    if parent then
        local item1 = CCSprite:createWithSpriteFrameName("wGuideFlicker_r2.png")
        item1:setAnchorPoint(ccp(0.5,0.5))
        item1:setPosition(getCenterPoint(parent))
        parent:addChild(item1)
        local acRotate = CCRotateBy:create(3,180)
        local acForever = CCRepeatForever:create(acRotate)
        item1:runAction(acForever)

        local item2 = CCSprite:createWithSpriteFrameName("wGuideFlicker_tri.png")
        item2:setAnchorPoint(ccp(0.5,0.5))
        item2:setPosition(getCenterPoint(parent))
        parent:addChild(item2)
        local scaleTo21=CCScaleTo:create(0.5, 0.7);
        local scaleTo22=CCScaleTo:create(0.5, 1);
        local acArr2=CCArray:create()
        acArr2:addObject(scaleTo21)
        acArr2:addObject(scaleTo22)
        local seq2=CCSequence:create(acArr2)
        local acForever2 = CCRepeatForever:create(seq2)
        item2:runAction(acForever2)

        local item3 = CCSprite:createWithSpriteFrameName("wGuideFlicker_inR.png")
        item3:setAnchorPoint(ccp(0.5,0.5))
        item3:setPosition(getCenterPoint(parent))
        parent:addChild(item3)
        local scaleTo31=CCScaleTo:create(0.5, 0.6);
        local scaleTo32=CCScaleTo:create(0.5, 1.1);
        local acArr3=CCArray:create()
        acArr3:addObject(scaleTo31)
        acArr3:addObject(scaleTo32)
        local seq3=CCSequence:create(acArr3)
        local acForever3 = CCRepeatForever:create(seq3)
        item3:runAction(acForever3)

        local item4 = CCSprite:createWithSpriteFrameName("wGuideFlicker_r1.png")
        item4:setAnchorPoint(ccp(0.5,0.5))
        item4:setPosition(getCenterPoint(parent))
        parent:addChild(item4)
        local scaleTo41=CCScaleTo:create(1, 0.6);
        local scaleTo42=CCScaleTo:create(0, 3);
        local fade40 = CCFadeTo:create(0,0)
        local fade41 = CCFadeTo:create(0.5,255)
        local fade42 = CCFadeTo:create(0.5,0)
        local acArr41=CCArray:create()
        acArr41:addObject(scaleTo41)
        acArr41:addObject(scaleTo42)
        local seq41=CCSequence:create(acArr41)
        local acArr42=CCArray:create()
        acArr42:addObject(fade40)
        acArr42:addObject(fade41)
        acArr42:addObject(fade42)
        local seq42=CCSequence:create(acArr42)
        local acForever41 = CCRepeatForever:create(seq41)
        local acForever42 = CCRepeatForever:create(seq42)
        item4:runAction(acForever41)
        item4:runAction(acForever42)

        local item5 = CCSprite:createWithSpriteFrameName("wGuideFlicker_in.png")
        item5:setAnchorPoint(ccp(0.5,0.5))
        item5:setPosition(getCenterPoint(parent))
        parent:addChild(item5)
        local scaleTo51=CCScaleTo:create(0.5, 1.5);
        local scaleTo52=CCScaleTo:create(0.5, 1);
        local fade50 = CCFadeTo:create(0,0)
        local fade51 = CCFadeTo:create(0.5,255)
        local fade52 = CCFadeTo:create(0.5,0)
        local acArr51=CCArray:create()
        acArr51:addObject(scaleTo51)
        acArr51:addObject(scaleTo52)
        local seq51=CCSequence:create(acArr51)
        local acArr52=CCArray:create()
        acArr52:addObject(fade50)
        acArr52:addObject(fade51)
        acArr52:addObject(fade52)
        local seq52=CCSequence:create(acArr52)
        local acForever51 = CCRepeatForever:create(seq51)
        local acForever52 = CCRepeatForever:create(seq52)
        item5:runAction(acForever51)
        item5:runAction(acForever52)

        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_SRC_ALPHA
        blendFunc.dst=GL_ONE
        item1:setBlendFunc(blendFunc)
        item2:setBlendFunc(blendFunc)
        item3:setBlendFunc(blendFunc)
        item4:setBlendFunc(blendFunc)
        item5:setBlendFunc(blendFunc)


        local function playEff()
            G_addOneEff(parent, getCenterPoint(parent), 28, "wGuideGlow_",{isRemove=true,isOne=true,startIdx=9,scale=1,delay=1/30,isblend=true,isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})--&&
        end
        local callFuncPlay=CCCallFunc:create(playEff)
        local delayPlay1=CCDelayTime:create(0.3)
        local delayPlay2=CCDelayTime:create(0.7)
        local acArrPlay=CCArray:create()
        acArrPlay:addObject(delayPlay1)
        acArrPlay:addObject(callFuncPlay)
        acArrPlay:addObject(delayPlay2)
        local seqPlay=CCSequence:create(acArrPlay)
        local acForeverPlay = CCRepeatForever:create(seqPlay)
        parent:runAction(acForeverPlay)
    else
        
    end
    
end

function newGuidMgr:tick()
end

function newGuidMgr:isNewGuiding()
    return self.isGuiding
end

function newGuidMgr:endNewGuid()
    G_movgaTrackCompletedTutorialEvent()
    statisticsHelper:tutorial(24, endStep - 1)
    playerVoApi:setTutorial(9)
    if (G_curPlatName() == "9005002" and G_Version >= 12) or G_curPlatName() == "9005047" then
    else
        local tmpTb = {}
        tmpTb["action"] = "newPlayerGuidEnd"
        local cjson = G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    end
    
    self:setCurStep(endStep)

    self:flagStep()
    
    G_getGMautoNote()
    
    -- require "luascript/script/componet/popDialog"
    -- popDialog:createNewGuid(sceneGame, 30, getlocal("newGiftTitle"))
    
    PlayBackGroundEffect(audioCfg.backGround)
    
    self.isGuiding = false
    
    if G_curPlatName() == "9009001" or G_curPlatName() == "9009002" or G_curPlatName() == "9009005" then
        local tmpTb = {}
        tmpTb["action"] = "newGuideEnd"
        local cjson = G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    end
    
    G_SyncData()

    portScene:removeNewGuide3EnemyBuild(nil, true)

    self:clear()
    
    mainUI:showNewGiftsDialogAfterNewGuid(true)

    if mainUI then
        mainUI:pushSmallMenu()
    end

    if mainUiQuickBtn then
        mainUiQuickBtn:displayAllBtn()
    end
end

function newGuidMgr:close()
    
end

function newGuidMgr:clear()
    if self.battleBg then
        self.battleBg:removeFromParentAndCleanup(true)
        self.battleBg = nil
    end
    
    if self.quan ~= nil then
        self.quan:stopAllActions()
        self.quan:removeFromParentAndCleanup(true)
        self.quan = nil
    end
    if self.quan_out ~= nil then
        self.quan_out:stopAllActions()
        self.quan_out:removeFromParentAndCleanup(true)
        self.quan_out = nil
    end
    if self.bgLayer ~= nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    -- battleScene.battlePaused=false
    self.selectSp = nil
    self.panle = nil
    self.arrow = nil
    self.handlerSp=nil
    self.guidLabel = nil
    self.closeBtn = nil
    self.headerSprie = nil
    self.gn = nil
    self.dArrowSp = nil
    self.storyMapDialog = nil

    self.isGuiding = false
    self.isTextGoing = false
    self.curStep = 1
    self.curTask = 1
    self.lastGirlPos = 0
    self.waitFight=nil

    if self.path then
        package.loaded[self.path] = nil
        self.path = nil
    end
    
    if self.addJpgUrl then
        for k, v in pairs(self.addJpgUrl) do
            G_rj(v)
        end
    end
    self.addJpgUrl = nil
    
    G_rp("boatImage/newUI2/newGuide/newGuideImage3")
    G_rp("public/player/createRoleImage")
end

function newGuidMgr:getTaskID(cmd)
    if self.curStep and self.curStep >= endStep then
        return 10
    else
        return 1
    end
end

function newGuidMgr:toNextAfterOpenResourceDialog()
   return false
end

--选择铁矿厂后执行下一步
function newGuidMgr:toNextAfterSelectMetal()
    return false
end

--建造完铁矿厂后执行下一步
function newGuidMgr:toNextAfterBuildMetal()
    return false
end

function newGuidMgr:toNextAfterSelectCommanderCenter()
    return false
end

function newGuidMgr:toNextAfterUpgradeCommanderCenter()
    return false
end

function newGuidMgr:toNextAfterOpenTankFactory()
    return false
end

function newGuidMgr:toNextAfterAddTanks()
    if self.curStep==step_hc33 then
        self:toNextStep()
        return true
    else
        return false
    end
end

function newGuidMgr:toNextAfterAddTanksSuccess()
    if self.curStep==step_hc34 then
        self:toNextStep()
        return true
    else
        return false
    end
end

--判断新手引导当前步骤时是否禁止点击切换玩家信息面板页签
function newGuidMgr:checkIfForBidSelectPlayerTab()
    return false
end

function newGuidMgr:toNextAfterSelectPlayerTab2()
   return false
end

--判断新手引导当前步骤时是否可以点击该建筑  bid  建筑ID
function newGuidMgr:checkIfForbidClickBuilding(bid)
    return false
end

--新手引导期间是否限制点击主场景中的按钮（只能点击关卡和任务）
function newGuidMgr:checkIfForBidClickMainBtns(tag)
    return false
end

function newGuidMgr:checkIfToNextWhenCloseDialog()
    if self.curStep==step_hc17 or self.curStep==step_hc35 or self.curStep==step_hc62 then
        self:toNextStep()
        return true
    else
        return false
    end
end

function newGuidMgr:checkIfToNextWhenOpenCleanDialog()
    if self.curStep==step_hc18 then
        self:toNextStep()
        return true
    else
        return false
    end
end

function newGuidMgr:checkCanClkTaskBtn()
    print("check....dsf", self.curStep)
    if self.curStep==step_hc21 or self.curStep==step_hc29 or self.curStep==step_hc40 or self.curStep==step_hc48 or self.curStep==step_hc57 or self.curStep==step_hc64 then
        return true
    else
        return false
    end
end

function newGuidMgr:checkIfToNextWhenUnlock()
    if self.curStep==step_hc19 then
        self:toNextStep()
        return true
    else
        return false
    end
end

function newGuidMgr:canShowTaskTab2()
    if self.curStep then
        return self.curStep>step_hc54
    else
        return true
    end
end

-- 升级基地
function newGuidMgr:gotoLevelUpBuild()
    if self.curStep==step_hc61 then
        self:toNextStep()
        return true
    else
        return false
    end
end

function newGuidMgr:checkShowHcgcBtn()
    if self.curStep<step_hc19 then
        return 0
    elseif self.curStep>step_hc19 and self.curStep<step_hc63 then
        return 1
    else
        return -1
    end
end

function newGuidMgr:checkIfOpenHCTaskDialog()
    if self.curStep==step_hc21 or self.curStep==step_hc29 or self.curStep==step_hc40 or self.curStep==step_hc48 or self.curStep==step_hc57 or self.curStep==step_hc64 then
        self:toNextStep()
        return true
    else
        return false
    end
end

function newGuidMgr:checkIfOpenTankFactooryDialog()
    if self.curStep==step_hc31 then
        self:toNextStep()
        return true
    else
        return false
    end
end

-- 关闭任务继续
function newGuidMgr:closeTask()
    if self.curStep==step_hc41 or self.curStep==step_hc49 or self.curStep==step_hc58 then
        return true
    else
        return false
    end
end

-- 领取任务奖励
function newGuidMgr:drawTaskAward()
    if self.curStep==step_hc65 then
        self:toNextStep()
        return true
    else
        return false
    end
end

-- 跳过任务第二个页签
function newGuidMgr:gotoTaskTab2()
    if self.curStep==step_hc64 then
        return true
    else
        return false
    end
end

-- 点击任务第二个页签
function newGuidMgr:checkClkTaskTab2()
    if self.curStep==step_hc58 then
        self:toNextStep()
        return true
    else
        return false
    end
end

function newGuidMgr:checkIfOpenChapter()
    if self.curStep==step_hc50 then
        self:toNextStep()
        return true
    else
        return false
    end
end

function newGuidMgr:checkIfOpenChapter2()
    if self.curStep==step_hc51 then
        -- self:toNextStep()
        return true
    else
        return false
    end
end

-- 前往主建筑
function newGuidMgr:checkLevelUpBuild()
    if self.curStep==step_hc59 then
        self:toNextStep()
        return true
    else
        return false
    end
end

-- 点击主建筑
function newGuidMgr:checkClkBuild()
    if self.curStep==step_hc60 then
        self:toNextStep()
        return true
    else
        return false
    end
end

function newGuidMgr:checkIfTankUnlock()
    if self.curStep==step_hc32 then
        self:toNextStep()
        return true
    else
        return false
    end
end

function newGuidMgr:checkIs67()
    if self.curStep==step_hc67 then
        return true
    else
        return false
    end
end

function newGuidMgr:checkIs68()
    if self.curStep==step_hc68 then
        return true
    else
        return false
    end
end

function newGuidMgr:checkIs69()
    if self.curStep==step_hc69 then
        return true
    else
        return false
    end
end

function newGuidMgr:checkIs70()
    if self.curStep==step_hc70 then
        return true
    else
        return false
    end
end

function newGuidMgr:checkIs71()
    if self.curStep==step_hc71 then
        return true
    else
        return false
    end
end

function newGuidMgr:checkIs72()
    if self.curStep==step_hc72 then
        return true
    else
        return false
    end
end

function newGuidMgr:checkIs73()
    if self.curStep==step_hc73 then
        return true
    else
        return false
    end
end

function newGuidMgr:checkIfNeedAllFight(tag)
    if self:isNewGuiding() == true then
        if self.curStep == step_hc52 and tag == 10001 then
            print("新手引导：点击关卡1")
            self:allFight(1) -- 新手引导（第3步,第6步）
            return true
        end
        return false
    end
    return false
end

function newGuidMgr:toNextAfterSelectTanks()
    return false
end

--新手引导：领取战斗奖励完成，关闭关卡ui
function newGuidMgr:checkIfEndBattle()
    if self:isNewGuiding() == true and self.curStep == step_hc54 then
        self:toNextStep()
        return true
    end
    return false
end

--打完一关关卡是否不关闭关卡面板直接打下一关
function newGuidMgr:checkIfBattleContinue()
    --该版新手引导没有这一步
    return false
end

--点击关卡按钮后是否直接打开世界地图（不经过章节选择）
function newGuidMgr:checkIfOpenStoryMap()
    if self:isNewGuiding() == true and self.curStep == step_hc50 then
        self:toNextStep(step_hc52)
        return true
    end
    return false
end

--是否统率升级成功
function newGuidMgr:checkIfTroopUp()
    return false
end

--是否技能升级成功
function newGuidMgr:checkIfSkillUp()
    return false
end

--判断在新手引导期间是否可以选择最大战力
function newGuidMgr:checkIfTouchBestFight()
    return true
end

--判断在新手引导期间是否可以选择进攻
function newGuidMgr:checkIfTouchFight()
    return true
end

--新手引导是否不显示战斗结果
function newGuidMgr:checkIfForBidBattleResuil()
    return false
end

function newGuidMgr:checkIfForBidPlayMusic()
    return false
end

function newGuidMgr:toNextAfterDone()
   if self:isNewGuiding() == true then --新手引导
        self:toNextStep()--新手引导（点击关卡图标）
        return true
    end
    return false
end

--是否在新手引导期间显示主线任务引导
function newGuidMgr:checkIfShowMainTask()
    if self:isNewGuiding() == true then
        return false
    end
    return true
end

function newGuidMgr:checkIfCanClickMainTask()
    if self.isGuiding == true then
        return false
    end
    return true
end

function newGuidMgr:getGuidCfg(step)
    return newGuidCfg[step or self.curStep]
end

function newGuidMgr:canShowChapterBtn()
    return false
end

function newGuidMgr:checkEnterChapterTask()
    return false
end

-- 检查进入合成工厂
function newGuidMgr:checkEnterHc()
    print("fslfjsdlf.....", self:isInTb(self.curStep, nextTb), self.curStep)
    if self:isNewGuiding() == true then
        if self:isInTb(self.curStep, nextTb)==true or self:isInTb(self.curStep, hcTb)==true or self:isInTb(self.curStep, clkTb)==true  then
            self:toNextStep()
        end
    end
end

function newGuidMgr:showChapterAction(params)
    local showChapterEnd = false
    local showSpTb = {}
    
    local chapterBg
    local function clickBgHandler()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if showChapterEnd == true then -- 显示完成，可以点击下一步
            local function removeAllSpAndNext()
                if chapterBg then
                    chapterBg:removeFromParentAndCleanup(true)
                    chapterBg = nil
                end
                if params.callBack then
                    params.callBack()
                end
            end
            local spNum = #showSpTb
            for k, v in pairs(showSpTb) do
                local time = 0.3 - 0.02 * k
                if k >= spNum then
                    v:runAction(G_getActionSequence({CCFadeOut:create(time), CCCallFunc:create(removeAllSpAndNext)}))
                else
                    v:runAction(CCFadeOut:create(time))
                end
            end
        end
    end
    
    local chapterId = params.chapterId
    local chapterPath = "boatImage/newUI2/newGuide/chapter/guide3_chapter_"..chapterId..".jpg"
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    chapterBg = LuaCCSprite:createWithFileName(chapterPath, clickBgHandler)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    if chapterBg then
        if self.addJpgUrl == nil then
            self.addJpgUrl = {}
        end
        table.insert(self.addJpgUrl, chapterPath)
    end
    chapterBg:setAnchorPoint(ccp(0.5, 0.5))
    chapterBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2)
    chapterBg:setOpacity(0)
    chapterBg:setScaleY(G_VisibleSizeHeight / chapterBg:getContentSize().height)
    chapterBg:setTouchPriority(-321)
    params.parent:addChild(chapterBg, params.bgLayerNum)
    table.insert(showSpTb, chapterBg)

    if params.actionType == nil then
        params.actionType = 1
    end

    local nameAlign = kCCTextAlignmentRight
    local anchorX = 1
    local startPosX, startPosY = G_VisibleSizeWidth, G_VisibleSizeHeight / 3
    if params.actionType == 2 then
        startPosX, startPosY = 0, G_VisibleSizeHeight - 120
        anchorX = 0
        nameAlign = kCCTextAlignmentLeft
    end
    local endPosX = startPosX
    
    local chapterNameBg = CCSprite:createWithSpriteFrameName("guide3_black_bar.png")
    chapterNameBg:setAnchorPoint(ccp(anchorX, 1))
    chapterNameBg:setPosition(startPosX + chapterNameBg:getContentSize().width * math.pow(-1, params.actionType - 1), startPosY)
    if params.actionType == 2 then
        chapterNameBg:setFlipX(true)
    end
    params.parent:addChild(chapterNameBg, params.bgLayerNum + 1)
    table.insert(showSpTb, chapterNameBg)
    
    local chapterNameLb = GetTTFLabelWrap(getlocal("newguide3_chapter_name"..chapterId), G_getLS(40, 28), CCSizeMake(chapterNameBg:getContentSize().width - 20, 0), nameAlign, kCCVerticalTextAlignmentCenter)
    chapterNameLb:setAnchorPoint(ccp(0, 0.5))
    chapterNameLb:setPosition(10, chapterNameBg:getContentSize().height / 2)
    chapterNameBg:addChild(chapterNameLb)
    table.insert(showSpTb, chapterNameLb)
    
    local chapterTextLb = GetTTFLabelWrap(getlocal("newguide3_chapter_text"..chapterId), G_getLS(24, 20), CCSizeMake(G_VisibleSizeWidth / 2, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    chapterTextLb:setAnchorPoint(ccp(anchorX, 1))
    chapterTextLb:setPosition(chapterNameBg:getPositionX(), chapterNameBg:getPositionY() - chapterNameBg:getContentSize().height - 20)
    chapterTextLb:setColor(G_newGuideFontColor)
    params.parent:addChild(chapterTextLb, params.bgLayerNum + 1)
    table.insert(showSpTb, chapterTextLb)
    
    local skipSp = CCSprite:createWithSpriteFrameName("guide3_next_btn.png")
    skipSp:setAnchorPoint(ccp(1, 0.5))
    skipSp:setPosition(G_VisibleSizeWidth - 20, G_VisibleSizeHeight * 0.08)
    skipSp:setOpacity(0)
    params.parent:addChild(skipSp, params.bgLayerNum + 1)
    table.insert(showSpTb, skipSp)
    
    local skipLb = GetTTFLabel(getlocal("newGuide3_btn_skip"), G_getLS(30, 28))
    skipLb:setAnchorPoint(ccp(1, 0.5))
    skipLb:setPosition(skipSp:getPositionX() - skipSp:getContentSize().width - 5, skipSp:getPositionY())
    skipLb:setOpacity(0)
    skipLb:setColor(G_newGuideFontColor)
    params.parent:addChild(skipLb, params.bgLayerNum + 1)
    table.insert(showSpTb, skipLb)
    
    local function fadeEndHandler()
        local function showEnd()
            showChapterEnd = true
        end
        local function showSkipHandler()
            skipSp:runAction(CCFadeIn:create(0.5))
            skipLb:runAction(G_getActionSequence({CCFadeIn:create(0.5), CCCallFunc:create(showEnd)}))
        end
        chapterNameBg:runAction(CCMoveTo:create(0.2, ccp(endPosX, chapterNameBg:getPositionY())))
        local showSkipFunc = CCCallFunc:create(showSkipHandler)
        chapterTextLb:runAction(G_getActionSequence({CCDelayTime:create(0.15), CCMoveTo:create(0.2, ccp(endPosX + chapterNameLb:getPositionX() * math.pow(-1, params.actionType), chapterTextLb:getPositionY())), showSkipFunc}))
    end
    local fadeIn = CCFadeIn:create(0.5)
    local fadeFunce = CCCallFunc:create(fadeEndHandler)
    chapterBg:runAction(G_getActionSequence({fadeIn, fadeFunce}))
end