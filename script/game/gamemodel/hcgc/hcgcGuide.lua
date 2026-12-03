hcgcGuide={
}

function hcgcGuide:toNextStep(tix, curStep, cacheType, showStr)
    self.cacheType=cacheType

    if self.isInGuid==nil then
        self.isInGuid=true
        -- G_ap("boatImage/newUI2/newUI_guideFlicker")
        -- G_ap("boatImage/newUI2/newUI_guideGlow")
        require "luascript/script/config/gameconfig/hcgcGuidCfg"
    end

    self:removeEff()
    self.curStep = curStep or self.curStep
    local gCfg=hcgcGuidCfg[tix][self.curStep]

    if self.curStep and self.curStep~=0 then
        -- 读取配置中是否显示对话框，以及对话框的位置
        if hcgcGuidCfg[tix] and gCfg and gCfg.havePanel and gCfg.havePanel == true then
            self.havePanel = true
            self.panelLable = "hcgcGuide_lb_".."_"..tix.."_"..self.curStep
            if gCfg.panelPos then
                self.panelPos = gCfg.panelPos
            end
        else
            self.havePanel = false
        end
        
        if showStr then
            self.panelLable=showStr
        end
        
        local posTb = gCfg.flickerPos
        self:addEff(sceneGame, posTb, nil, tix)
        self.curStep = gCfg.toStepId

        if tix==7 then
            hcgcVoApi:setFullStep(self.curStep-1)
        end

        if gCfg and gCfg.portFocus ~= nil then
           portScene:focus(gCfg.portFocus.x,gCfg.portFocus.y)
        end
    else
        self:stopGuide()
    end

    return self.guidLabel
end

function hcgcGuide:getCurStep()
    return self.curStep
end

-- 背包用，手指滑动
function hcgcGuide:addHandMove()
    local allCellTb=hcgcVoApi:getCellList()
    local cInfo1=allCellTb[25]
    local pos1=ccp(cInfo1.sx+cInfo1.cw, cInfo1.sy)
    local pos2=ccp(430, 25)
    self.quan=G_addSp(sceneGame, pos1, "hggc_handle.png", {anchorCcp=ccp(0.5,0.5), childNum=hcgcVoApi:getAllChildNum()+1000, opacity=200, tag=1101} )
    self.quan:setScale(1.2)

    local function callBack()
        self.quan:setVisible(false)
    end
    local function callBack2()
        self.quan:setPosition(pos1)
        self.quan:setScale(1.2)
        self.quan:setVisible(true)
    end
    local scaleTo = CCScaleTo:create(0.5, 1)
    local moveTo = CCMoveTo:create(1.5,pos2)
    local callFunc=CCCallFunc:create(callBack)
    local callFun2=CCCallFunc:create(callBack2)
    local acDelay = CCDelayTime:create(1.5)
    local acArr = CCArray:create()
    acArr:addObject(scaleTo)
    acArr:addObject(moveTo)
    acArr:addObject(callFunc)
    acArr:addObject(acDelay)
    acArr:addObject(callFun2)
    local seq = CCSequence:create(acArr)
    self.quan:runAction(CCRepeatForever:create(seq))

    local function hideFun()
        self:stopGuide()
    end

    self.forbidBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRectMake(2,2,2,2),hideFun)
    self.forbidBg:setAnchorPoint(ccp(0.5,0.5))
    self.forbidBg:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2))
    self.forbidBg:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
    self.forbidBg:setTouchPriority(-999)
    self.forbidBg:setOpacity(0)
    local hitBoxW = 250
    local half = hitBoxW/2
    self:setBgNoSallowArea(CCRectMake(pos1.x-half,pos1.y-half,hitBoxW,hitBoxW))
    sceneGame:addChild(self.forbidBg,8) --背景透明遮挡层，第7层
end

function hcgcGuide:addQuan(parent, posTb, isSceneGame, tix)
    local delayTime = 0.6

    self.quan = CCNode:create()
    self.quan:setPosition(posTb)
    self.quan:setVisible(false)
    parent:addChild(self.quan,99999)

    local item1 = CCSprite:createWithSpriteFrameName("wGuideFlicker_r2.png")
    item1:setAnchorPoint(ccp(0.5,0.5))
    item1:setPosition(ccp(0,0))
    self.quan:addChild(item1)
    local acRotate = CCRotateBy:create(3,180)
    local acForever = CCRepeatForever:create(acRotate)
    item1:runAction(acForever)

    local item2 = CCSprite:createWithSpriteFrameName("wGuideFlicker_tri.png")
    item2:setAnchorPoint(ccp(0.5,0.5))
    item2:setPosition(ccp(0,0))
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
    item3:setPosition(ccp(0,0))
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
    item4:setPosition(ccp(0,0))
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
    item5:setPosition(ccp(0,0))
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


    local function playEff()
        G_addOneEff(self.quan, ccp(0,0), 28, "wGuideGlow_",{isRemove=true,isOne=true,startIdx=9,scale=1,delay=1/30,isblend=true,isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})--&&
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
    self.quan:runAction(acForeverPlay)

    
    local function showQuan()
        self.quan:setVisible(true)
    end
    local delay=CCDelayTime:create(delayTime)
    local callFuncShow=CCCallFunc:create(showQuan)
    local acArrShow=CCArray:create()
    acArrShow:addObject(delay)
    acArrShow:addObject(callFuncShow)
    local seqShow=CCSequence:create(acArrShow)
    self.quan:runAction(seqShow)

    local function hideFun()
        if hcgcGuidCfg[tix] and hcgcGuidCfg[tix][self.curStep-1] and hcgcGuidCfg[tix][self.curStep-1].clickToNext then
            self:toNextStep(tix, self.curStep, self.cacheType)
        else
            self:stopGuide()
        end
    end

    self.forbidBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRectMake(2,2,2,2),hideFun)
    self.forbidBg:setAnchorPoint(ccp(0.5,0.5))
    self.forbidBg:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2))
    self.forbidBg:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
    self.forbidBg:setTouchPriority(-999)
    self.forbidBg:setOpacity(0)
    local hitBoxW = 200
    local half = hitBoxW/2
    self:setBgNoSallowArea(CCRectMake(posTb.x-half,posTb.y-half,hitBoxW,hitBoxW))
    sceneGame:addChild(self.forbidBg,8) --背景透明遮挡层，第7层
end

function hcgcGuide:addEff(parent, posTb, isSceneGame, tix)
    self:removeEff()

    if tix==7 and self.curStep and self.curStep==1 then
        self:addHandMove()
    elseif tix==11 and self.curStep and self.curStep==7 then 
        self.quan = CCNode:create()
        self.quan:setVisible(false)
        parent:addChild(self.quan,99999)
    else
        self:addQuan(parent, posTb or ccp(9999,0), isSceneGame, tix)
    end

    local function hideFun()
        self:stopGuide()
    end
    E_dealyFun(self.quan, 59, hideFun)

    if true then
        if self.havePanel == true then
            local capInSet = CCRectMake(20, 20, 10, 10);
            self.headerSprie =LuaCCScale9Sprite:createWithSpriteFrameName("chapterTask_syPanel_new.png",CCRectMake(3, 180, 1, 1),function ()end)--对话背景
            self.headerSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth,193))
            self.headerSprie:setAnchorPoint(ccp(0.5,0.5));
            self.headerSprie:setTouchPriority(0)
            if self.panelPos then
                self.headerSprie:setPosition(self.panelPos)
            else
                self.headerSprie:setPosition(ccp(G_SW/2,G_SH/2))
            end
            
            sceneGame:addChild(self.headerSprie,10)
            local girlSp = G_addSp(self.headerSprie, ccp(0,0), "guide3_hero_man1_new.png")
            local titleBg = CCSprite:createWithSpriteFrameName("chapterTask_syGuidBg_new.png")
            titleBg:setAnchorPoint(ccp(0,1))
            titleBg:setPosition(ccp(girlSp:getContentSize().width-10,self.headerSprie:getContentSize().height-1))
            self.headerSprie:addChild(titleBg)

            local titleLb = GetTTFLabel(getlocal("newUI_speed_lb39"),G_getLS(20,16))
            titleLb:setAnchorPoint(ccp(0,0.5))
            titleLb:setPosition(ccp(girlSp:getContentSize().width-10,titleBg:getPositionY()-titleBg:getContentSize().height * 0.5))
            self.headerSprie:addChild(titleLb)

            self.guidLabel=GetTTFLabelWrap(getlocal(self.panelLable),G_getLS(22,18),CCSize(G_VisibleSize.width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            self.guidLabel:setAnchorPoint(ccp(1,1))
            self.guidLabel:setPosition(ccp(self.headerSprie:getContentSize().width-20,self.headerSprie:getContentSize().height/2+50))
            self.headerSprie:addChild(self.guidLabel) --添加文本框
        end
    end
end

function hcgcGuide:setBgNoSallowArea(area)
    self.isShow = false --设置是否显示点击区域 测试用
    local pos = area
    if self.noSallowArea ~= nil then
        pos = self.noSallowArea
    end
    if self.forbidBg then
        self.forbidBg:setNoSallowArea(pos)
        if self.isShow == true then
            self.tempShow=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRectMake(2,2,2,2),function () end)
            self.tempShow:setAnchorPoint(ccp(0,0))
            self.tempShow:setPosition(ccp(pos:getMinX(),pos:getMinY()))
            self.tempShow:setContentSize(CCSizeMake(pos:getMaxX()-pos:getMinX(),pos:getMaxY()-pos:getMinY()))
            self.tempShow:setTouchPriority(999)
            self.tempShow:setOpacity(100)
            sceneGame:addChild(self.tempShow,99)
        end
    end
end

function hcgcGuide:stopGuide()
    G_setCache(self.cacheType or "", "false")
    self.isInGuid=nil
    self.panelPos=nil
    self.noSallowArea=nil
    self.curStep=nil
    self.havePanel=nil
    self.panelLable=nil
    self:removeEff()
    hcgcVoApi:setFullStep(nil)
    -- G_rp("boatImage/newUI2/newUI_guideFlicker")
    -- G_rp("boatImage/newUI2/newUI_guideGlow")
end

function hcgcGuide:removeEff()
    if self.forbidBg ~= nil then
        self.forbidBg:removeFromParentAndCleanup(true)
        self.forbidBg = nil
    end
    if self.quan ~= nil then
        self.quan:stopAllActions()
        self.quan:removeFromParentAndCleanup(true)
        self.quan = nil
    end
    if self.headerSprie ~= nil then
        self.headerSprie:removeFromParentAndCleanup(true)
        self.headerSprie = nil
    end
    if self.tempShow ~= nil then
        self.tempShow:removeFromParentAndCleanup(true)
        self.tempShow = nil
    end
    if self.toNextLayer ~= nil then
        self.toNextLayer:removeFromParentAndCleanup(true)
        self.toNextLayer = nil
    end
end

