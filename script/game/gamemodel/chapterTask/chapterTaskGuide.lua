chapterTaskGuide={
}
-- USE_PRINT_R = 1
require "luascript/script/config/gameconfig/chapterTaskGuidePosCfg"
function chapterTaskGuide:getCurTask()
    return self.taskType
end

function chapterTaskGuide:toNextStep(taskCfg,bid,curStep,jump)
    self:removeEff()
    if taskCfg then
        self.taskType=taskCfg.type
        self.taskCfg=taskCfg
    end
    self.curStep = curStep
    if self.isInGuide ~= true then
        -- G_ap("boatImage/newUI2/newUI_guideFlicker")
        -- G_ap("boatImage/newUI2/newUI_guideGlow")
        self.isInGuide = true
    end
    if jump and jump == true then
        self.jump = true
    else
        self.jump = nil
    end

    -- local curIdx=chapterTaskVoApi:getChapterIndex()
    local curIdx=chapterTaskVoApi:getCurIdx()

    if bid == "mine" and curStep == nil then
        bid = self:processDataForMine()
    end

    if bid then --到点击建筑为止的引导
        chapterTaskVoApi:setGuideState(true,self.taskCfg,self.curStep)
        local bCfg = homeCfg.buildingUnlock[bid]
        if taskCfg.havePanel and taskCfg.havePanel == true then
            self.havePanel = true
            self.panelLable = "taskGuide_lb_"..bid.."_0"
        else
            self.havePanel = false
        end
        if bCfg and bCfg.pos and portScene.clayer ~= nil then
            local scale = portScene.sceneSp:getScale()
            local x = G_SW/2-bCfg.pos[1]*scale
            local y = G_SH/2-bCfg.pos[2]*scale
            local posTb=portScene:checkBound(ccp(x,y))
            
            if self.jump == true then
                portScene:stopMoving()
                portScene:focus(posTb.x,posTb.y)
            else
                E_moveTo(portScene.clayer, posTb, 0.8)
            end

            if bid == 6 then
                self.isFold = true
            end
                        
            if bid == 113 or bid == 1 or bid == 4 or bid == 6 or bid == 2 or bid == 14 or bid == 9 or bid == 7 then
                if bid == 7 then
                    self.havePanel = true
                    self.panelLable = "taskGuide_lb_alliance"
                    self.panelPos = ccp(G_SW/2,G_SH/2-100)
                    chapterTaskVoApi:setGuideState("end")
                end
                self:addEff(portScene.sceneSp, ccp(bCfg.pos[1], bCfg.pos[2]), bid)
            else
                if bid == 105 then
                    chapterTaskVoApi:setGuideState("end")
                end
                self:addEff(portScene.sceneSp, ccp(bCfg.pos[1], bCfg.pos[2]), true)
            end
        elseif bid == "bag" then
            mainUI:tvrecoverToRecordPoint()
            self:addEff(sceneGame, ccp(530,50), "bag")
        elseif bid == "RankScene" then
            mainUI:tvrecoverToRecordPoint()
            self:addEff(sceneGame, ccp(171,50), "RankScene")
        elseif bid == "chapterTask" then
            self:addEff(sceneGame, ccp(40,240), "chapterTask")
        elseif bid == "cmdLv" then
            self.havePanel = true
            self.panelLable = "taskGuide_lb_cmdLv"
            chapterTaskVoApi:setGuideState("end")
            mainUI:tvrecoverToRecordPoint()
            self:addEff(sceneGame, ccp(G_getNewUINumber(355, 393),50), "cmdLv")
        elseif bid == "honorLevel" then
            self.havePanel = true
            self.panelLable = "taskGuide_lb_honorLevel"
            chapterTaskVoApi:setGuideState("end")
            mainUI:tvrecoverToRecordPoint()
            self:addEff(sceneGame, ccp(180,50), "honorLevel")
        elseif bid == "WorldMap" then
            self:addEff(sceneGame, ccp(60,50), "WorldMap")
        elseif bid == "playerDialog" then
            self:addEff(sceneGame, ccp(50,G_SH-50), "playerDialog")
        end
    elseif self.curStep ~= nil then --点击建筑后页面内的引导
        -- 读取配置中是否显示对话框，以及对话框的位置
        if chapterTaskGuidePosCfg[curIdx] and chapterTaskGuidePosCfg[curIdx][taskCfg.index] and chapterTaskGuidePosCfg[curIdx][taskCfg.index][self.curStep] and chapterTaskGuidePosCfg[curIdx][taskCfg.index][self.curStep].havePanel and chapterTaskGuidePosCfg[curIdx][taskCfg.index][self.curStep].havePanel == true then
            self.havePanel = true
            self.panelLable = "taskGuide_lb_"..curIdx.."_"..taskCfg.index.."_"..self.curStep
            if chapterTaskGuidePosCfg[curIdx][taskCfg.index][self.curStep].panelPos then
                self.panelPos = chapterTaskGuidePosCfg[curIdx][taskCfg.index][self.curStep].panelPos
            end
        else
            self.havePanel = false
        end
        -- 读取配置中是否自定义热区大小 self.noSallowArea
        if chapterTaskGuidePosCfg[curIdx] and chapterTaskGuidePosCfg[curIdx][taskCfg.index] and chapterTaskGuidePosCfg[curIdx][taskCfg.index][self.curStep] and chapterTaskGuidePosCfg[curIdx][taskCfg.index][self.curStep].noSallowArea then
            self.noSallowArea = chapterTaskGuidePosCfg[curIdx][taskCfg.index][self.curStep].noSallowArea
        else
            self.noSallowArea = nil
        end
        -- 读取配置中是否自定义引导消失时间 self.lastTime 默认5秒
        if chapterTaskGuidePosCfg[curIdx] and chapterTaskGuidePosCfg[curIdx][taskCfg.index] and chapterTaskGuidePosCfg[curIdx][taskCfg.index][self.curStep] and chapterTaskGuidePosCfg[curIdx][taskCfg.index][self.curStep].lastTime then
            self.lastTime = chapterTaskGuidePosCfg[curIdx][taskCfg.index][self.curStep].lastTime
        else
            self.lastTime = nil
        end
        -- 读取配置中是否自定义延迟时间 self.delay
        if chapterTaskGuidePosCfg[curIdx] and chapterTaskGuidePosCfg[curIdx][taskCfg.index] and chapterTaskGuidePosCfg[curIdx][taskCfg.index][self.curStep] and chapterTaskGuidePosCfg[curIdx][taskCfg.index][self.curStep].delay then
            self.delay = chapterTaskGuidePosCfg[curIdx][taskCfg.index][self.curStep].delay
        else
            self.delay = nil
        end
        
        local posTb = chapterTaskGuidePosCfg[curIdx][taskCfg.index][self.curStep].flickerPos
        self:addEff(sceneGame, posTb)
        if chapterTaskGuidePosCfg[curIdx][taskCfg.index][self.curStep].toStepId ~= 0 then
            self.curStep = chapterTaskGuidePosCfg[curIdx][taskCfg.index][self.curStep].toStepId
            chapterTaskVoApi:setGuideState(true,self.taskCfg,self.curStep)
        else --没有下一步的引导 toStepId为0
            chapterTaskVoApi:setGuideState("end",self.taskCfg,self.curStep)
        end
    elseif self.curStep == nil then
        self:stopGuide()
    end
end

--任务类型为jq37,jq23时，根据任务需求获取对应的建筑数据，并修改引导坐标
function chapterTaskGuide:processDataForMine()
    local taskCfg = self.taskCfg
    local taskFinishNeedLv = taskCfg.num[2]
    local sortAllBuildings = G_clone(buildingVoApi:getAllBuildings())
    local allBuildings = G_clone(buildingVoApi:getAllBuildings())
    local function sortFunc(a,b)
        if a and b and a.level and b.level then
            return a.level>b.level
        end
        return false
    end
    table.sort(sortAllBuildings,sortFunc)

    --先判断已解锁并且建筑完成的资源建筑有没有达到等级的 优先升级未满足条件的等级最高的建筑
    for k,v in pairs(sortAllBuildings) do
        if tonumber(v.status)==1 then
            if v.level>0 and (v.type == taskCfg.num[1] or taskCfg.type == "jq23") then
                if buildingVoApi:checkIsResource(v.id) == true and tonumber(v.level)<taskFinishNeedLv then
                    --如果有对应资源建筑，但未满足等级要求
                    self.curStep = 5
                    return v.id
                end
            end 
        end
    end

    --jq23指引玩家造新资源建筑时，指引建造现存数量最少的那一类
    local type1Num,type2Num,type3Num = 0,0,0
    for k, v in pairs(allBuildings) do
        if buildingVoApi:checkIsResource(v.id) == true then
            if v.type == 1 then
                type1Num = type1Num + 1
            elseif v.type == 2 then
                type2Num = type2Num + 1
            elseif v.type == 3 then
                type3Num = type3Num + 1
            end
        end
    end
    local minVal = math.min(type1Num,type2Num,type3Num)
    local step = 3
    if type1Num == minVal then
        step = 1
    elseif type2Num == minVal then
        step = 2
    end

    local buildVo=buildingVoApi:getBuildingVoByBtype(7)[1]
    local jsAreas= homeCfg.pIndexArrayByLevel
    for k,v in pairs(jsAreas) do
        if k<=buildVo.level then
            for i=1,#v do
                local tmpBuild=allBuildings[tonumber(v[i])]
                if tmpBuild.status == 0 and tmpBuild.id >= 16 and tmpBuild.id <= 45 then --指挥中心达到等级，解锁资源空地
                    --如果无对应资源建筑，但仍有空地
                    self.curStep = 1
                    if taskCfg.type == "jq23" then
                        self.curStep = step
                    end
                    return tmpBuild.id
                end
            end
        end
    end

    --既没有对应资源建筑，又没有空地 结束引导并提示无空地
    if self.jump == true then
        portScene:stopMoving()
        portScene:focus(-1325,0)
    else
        E_moveTo(portScene.clayer, ccp(-1325,0), 0.8)
    end
    chapterTaskVoApi:stopCurStep()
    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("guide_lb_noEmptyPlots"),30)

end

function chapterTaskGuide:checkTaskGuide(cTb)
    -- print("checkTaskGuide(......", self.taskType)
    -- for k,v in pairs(cTb) do
    --     print("....", k, v.taskType, v.posTb.x, v.posTb.y)
    --     if self.taskType and self.taskType==v.taskType then
    --         self:addEff(v.parent, v.posTb)
    --         if v.callFun then
    --             v.callFun(self.taskCfg)
    --         end
    --     end
    -- end
    return nil
end

function chapterTaskGuide:addEff(parent, posTb, isSceneGame)
    if self.isFold == true and mainUiQuickBtn then
        -- mainUI.btnBar3:hideAllBtn()
        mainUiQuickBtn:hideAllBtn()
    end
    self:removeEff()

    local delayTime = 0.3
    if self.delay ~= nil then
        delayTime = self.delay
    end
    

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
        self:stopGuide()
    end
    if self.lastTime then
        E_dealyFun(self.quan, self.lastTime, hideFun)
    else
        E_dealyFun(self.quan, 5, hideFun)
    end

    if true then
        self.forbidBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRectMake(2,2,2,2),hideFun)
        self.forbidBg:setAnchorPoint(ccp(0.5,0.5))
        self.forbidBg:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2))
        self.forbidBg:setContentSize(CCSizeMake(G_VisibleSize.width,G_VisibleSize.height))
        self.forbidBg:setTouchPriority(-999)
        self.forbidBg:setOpacity(0)
        local hitBoxW = 200
        local half = hitBoxW/2
        if isSceneGame then --addEff的parent参数，如果是portScene.sceneSp的话不能用同一个坐标
            if isSceneGame == 113 or isSceneGame == 1 or isSceneGame == 4 or isSceneGame == 2 then
                self:setBgNoSallowArea(CCRectMake(G_SW/2-half,G_SH-400,hitBoxW,hitBoxW))
            elseif isSceneGame == "bag" or isSceneGame == "RankScene" or isSceneGame == "chapterTask" or isSceneGame == "cmdLv" or isSceneGame == "WorldMap" or isSceneGame == "playerDialog" then
                self:setBgNoSallowArea(CCRectMake(posTb.x-half,posTb.y-half,hitBoxW,hitBoxW))
            elseif isSceneGame == 6 then
                self:setBgNoSallowArea(CCRectMake(G_SW/2-half,G_SH-350,hitBoxW,hitBoxW))
            elseif isSceneGame == 14 or isSceneGame == 7 then
                self:setBgNoSallowArea(CCRectMake(G_SW/2-half-20,G_SH/2-half+100,hitBoxW,hitBoxW))
            elseif isSceneGame == 9 then
                self:setBgNoSallowArea(CCRectMake(G_SW/2-half-145,G_SH/2-half,hitBoxW,hitBoxW))
            else
                self:setBgNoSallowArea(CCRectMake(G_SW/2-half,G_SH/2-half,hitBoxW,hitBoxW))
            end
        else
            self:setBgNoSallowArea(CCRectMake(posTb.x-half,posTb.y-half,hitBoxW,hitBoxW))
        end
        sceneGame:addChild(self.forbidBg,8) --背景透明遮挡层，第7层

        local function toNext()
            local state,taskCfg,step = chapterTaskVoApi:getGuideState()
            local curIdx = chapterTaskVoApi:getCurIdx()
            if state == "end" then
                chapterTaskVoApi:stopCurStep()
                if curIdx == "specialTask" then
                    G_closeAllCommonDialog()
                    G_closeAllSmallDialog()
                    chapterTaskGuide:toNextStep({index=4,havePanel=true},"chapterTask",curStep,curIdx)
                end
            elseif state == true and curIdx then
                chapterTaskVoApi:startCurStep()
            end
        end
        self.toNextLayer=CCLayer:create()
        self.toNextLayer:setTouchPriority(-998)
        self.toNextLayer:registerScriptTouchHandler(toNext,false,-998,true)
        self.toNextLayer:setTouchEnabled(true)
        sceneGame:addChild(self.toNextLayer,8) --执行下一步的layer,穿透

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

function chapterTaskGuide:setBgNoSallowArea(area)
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

function chapterTaskGuide:stopGuide()
    if self.isFold == true and mainUiQuickBtn then
        -- mainUI.btnBar3:openBtnSwitch()
        mainUiQuickBtn:displayAllBtn()
    end
    chapterTaskVoApi:setGuideState(false,nil,nil)
    chapterTaskVoApi:setCurIdx(nil)
    -- portScene.clayer:stopAllActions()
    self.isFold=nil
    self.jump=nil
    self.isInGuide=nil
    self.delay=nil
    self.panelPos=nil
    self.noSallowArea=nil
    self.taskType=nil
    self.taskCfg=nil
    self.curStep=nil
    self.havePanel=nil
    self.panelLable=nil
    self:removeEff()
    -- G_rp("boatImage/newUI2/newUI_guideFlicker")
    -- G_rp("boatImage/newUI2/newUI_guideGlow")
end

function chapterTaskGuide:removeEff()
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

