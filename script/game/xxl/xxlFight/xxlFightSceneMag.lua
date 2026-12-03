xxlFightSceneMag={}

function xxlFightSceneMag:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self 

    self.vo={}
    self.zpIng=false
    self.sceneSp=nil
    return nc
end

function xxlFightSceneMag:setScene(sceneSp)
    self.sceneSp=sceneSp
end

function xxlFightSceneMag:ins()
    if self.instance == nil then
        self.instance = self:new()
    end
    return self.instance
end

function xxlFightSceneMag:getFightVo()
    return self.vo
end

function xxlFightSceneMag:setFightVo(vo)
    self.vo=vo
end

function xxlFightSceneMag:fightOver()
    if xxlMag:ins().fightOver==true then
        return 
    end
    xxlMag:ins().fightOver=true
    local isWin=xxlFightSceneVoApi:checkAllDie()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.sxrpg then
            G_setCache("xxl_chapter_data","")
            xxlMag:ins():updateData(sData.data.sxrpg)
            
            local data={}
            data.isWin=isWin
            data.reward=sData.data.reward or {}
            local isHasRd=false
            for k,v in pairs(data.reward) do
                isHasRd=true
            end
            if isHasRd==true then
                FormatItem2(data.reward, true, true)
            end
            xxlFightSceneVoApi:showResultDialog(4, sceneGame, data)
        else
            G_closeAllCommonDialog()
            xxlDialog:showDialog(4)
        end
    end
    local curChapter=xxlMag:ins():getCurChapter()+1
    local key=self:getPw()
    socketHelper:sxrpg_endgame(curChapter, isWin==true and 1 or 0, key, isWin==false and 1 or nil, realSwitchSubTab)
end

function xxlFightSceneMag:useItemEff1(parent)
    local testTime=0
    local particle1=nil
    local particle2=nil
    local particle3=nil

    local oLayer=XXL_getScale9Sp(parent, ccp(0,0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), opacity=0})

    local sx=G_SW*0.5
    local planeSp=XXL_getSp(oLayer, ccp(sx,0), "xxl_eff_item1.png", {anchorCcp=ccp(0.5,1)})

    local function callFun2()
        planeSp:removeFromParentAndCleanup(true)
        planeSp=nil

        if particle1 then
            particle1:stopAllActions()
            particle1:removeFromParentAndCleanup(true)
            particle1=nil
        end
        if particle2 then
            particle2:stopAllActions()
            particle2:removeFromParentAndCleanup(true)
            particle2=nil
        end
        if particle3 then
            particle3:stopAllActions()
            particle3:removeFromParentAndCleanup(true)
            particle3=nil
        end
        if oLayer then
            oLayer:stopAllActions()
            oLayer:removeFromParentAndCleanup(true)
            oLayer=nil
        end
    end

    local function callFun()
        local acArr=CCArray:create()
        local moveTo1=CCMoveTo:create(0.5,ccp(0, G_SH*6))
        local callFunc=CCCallFunc:create(callFun2)
        acArr:addObject(moveTo1)
        acArr:addObject(callFunc)
        local seq=CCSequence:create(acArr)
        oLayer:runAction(seq)

        local cfg=sxrpgCfg.toolList[1]
        local targetTb,tLen=xxlSoliderMag:ins():getSkillTarget(cfg.targetNum, false)

        local function skillFun2(v)
            local function checkFun()
                eventDispatcher:dispatchEvent("xxlAttEvet")
            end
            v:beAttEff({isItem=true, hitNum=cfg.value}, checkFun)
        end

        for k,v in pairs(targetTb) do
            skillFun2(v)
        end
    end
    
    local acArr=CCArray:create()
    local moveTo1=CCMoveTo:create(0.67,ccp(sx, XXL_getH(planeSp)*0.5))
    local moveTo2=CCMoveTo:create(0.33,ccp(sx, XXL_getH(planeSp)*0.6))
    local moveTo3=CCMoveTo:create(1+testTime,ccp(sx, G_SH+XXL_getH(planeSp)*2))
    acArr:addObject(moveTo1)
    acArr:addObject(moveTo2)
    acArr:addObject(moveTo3)
    local seq=CCSequence:create(acArr)
    planeSp:runAction(seq)

    particle1 = CCParticleSystemQuad:create("public/xxl/xxl_eff_yan.plist")
    particle1:setPositionType(kCCPositionTypeFree)
    particle1:setPosition(sx, 30-XXL_getH(planeSp))
    oLayer:addChild(particle1, 1)
    -- XXL_setBF(particle1, GL_ONE, GL_ONE_MINUS_SRC_ALPHA)

    local acArr=CCArray:create()
    local moveTo1=CCMoveTo:create(0.67,ccp(sx, -XXL_getH(planeSp)*0.5))
    local moveTo2=CCMoveTo:create(0.33,ccp(sx, -XXL_getH(planeSp)*0.4))
    local moveTo3=CCMoveTo:create(1+testTime,ccp(sx, G_SH+XXL_getH(planeSp)))
    local callFunc=CCCallFunc:create(callFun)
    acArr:addObject(moveTo1)
    acArr:addObject(moveTo2)
    acArr:addObject(moveTo3)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    particle1:runAction(seq)

    particle3 = CCParticleSystemQuad:create("public/xxl/xxl_eff_yan2.plist")
    particle3:setPositionType(kCCPositionTypeGrouped)
    particle3:setPosition(sx, -XXL_getH(planeSp))
    oLayer:addChild(particle3,2)
    XXL_setBF(particle3, GL_SRC_ALPHA, GL_ONE)

    local acArr=CCArray:create()
    local moveTo1=CCMoveTo:create(0.67,ccp(sx, -XXL_getH(planeSp)*0.5))
    local moveTo2=CCMoveTo:create(0.33,ccp(sx, -XXL_getH(planeSp)*0.4))
    local moveTo3=CCMoveTo:create(1+testTime,ccp(sx, G_SH+XXL_getH(planeSp)))
    acArr:addObject(moveTo1)
    acArr:addObject(moveTo2)
    acArr:addObject(moveTo3)
    local seq=CCSequence:create(acArr)
    particle3:runAction(seq)

    particle2 = CCParticleSystemQuad:create("public/xxl/xxl_eff_huo.plist")
    particle2:setPositionType(kCCPositionTypeGrouped)
    particle2:setPosition(sx, -XXL_getH(planeSp))
    oLayer:addChild(particle2, 3)
    XXL_setBF(particle2, GL_SRC_ALPHA, GL_ONE)

    local acArr=CCArray:create()
    local moveTo1=CCMoveTo:create(0.67,ccp(sx, -XXL_getH(planeSp)*0.5))
    local moveTo2=CCMoveTo:create(0.33,ccp(sx, -XXL_getH(planeSp)*0.4))
    local moveTo3=CCMoveTo:create(1+testTime,ccp(sx, G_SH+XXL_getH(planeSp)))
    acArr:addObject(moveTo1)
    acArr:addObject(moveTo2)
    acArr:addObject(moveTo3)
    local seq=CCSequence:create(acArr)
    particle2:runAction(seq)
end

function xxlFightSceneMag:useItemEff2()
    local cfg=sxrpgCfg.toolList[2]
    local newVo={}
    newVo.skill=0
    newVo.para={cfg.value}
    newVo.turn=0
    newVo.targetNum=cfg.targetNum
    xxlSoliderMag:ins():playEff(newVo)
end

function xxlFightSceneMag:useItemEff3(parent)
    local testTime=0
    local particle1=nil
    local particle2=nil
    local particle3=nil
    local particle21=nil
    local particle22=nil
    local particle23=nil
    local sx=G_SW*0.5
    local addy=30

    local oLayer=XXL_getScale9Sp(parent, ccp(0,0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), opacity=0})

    local planeSp=XXL_getSp(oLayer, ccp(sx,0), "xxl_eff_item3.png", {anchorCcp=ccp(0.5,1)})

    local function callFun2()
        planeSp:removeFromParentAndCleanup(true)
        planeSp=nil
        if particle1 then
            particle1:stopAllActions()
            particle1:removeFromParentAndCleanup(true)
            particle1=nil
        end
        if particle2 then
            particle2:stopAllActions()
            particle2:removeFromParentAndCleanup(true)
            particle2=nil
        end
        if particle3 then
            particle3:stopAllActions()
            particle3:removeFromParentAndCleanup(true)
            particle3=nil
        end
    end

    local function callFun()
        local acArr=CCArray:create()
        local moveTo1=CCMoveTo:create(0.5,ccp(0, G_SH*6))
        local callFunc=CCCallFunc:create(callFun2)
        acArr:addObject(moveTo1)
        acArr:addObject(callFunc)
        local seq=CCSequence:create(acArr)
        oLayer:runAction(seq)

        local cfg=sxrpgCfg.toolList[3]
        print("...s.df.s.....", cfg.targetNum)
        local targetTb,tLen=xxlSoliderMag:ins():getSkillTarget(cfg.targetNum, false)

        local function skillFun2(v)
            local function checkFun()
                print("dis........")
                eventDispatcher:dispatchEvent("xxlAttEvet")
            end
            print("ski2.......")
            v:beAttEff({isItem=true, hitNum=cfg.value}, checkFun)
        end

        for k,v in pairs(targetTb) do
            skillFun2(v)
        end
    end

    local acArr=CCArray:create()
    local moveTo1=CCMoveTo:create(1+testTime,ccp(sx, G_SH+XXL_getH(planeSp)*2))
    local callFunc=CCCallFunc:create(callFun)
    acArr:addObject(moveTo1)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    planeSp:runAction(seq)

    -- 1
    local sx1=sx-XXL_getW(planeSp)*0.4
    particle1 = CCParticleSystemQuad:create("public/xxl/xxl_eff_shui.plist")
    particle1:setPositionType(kCCPositionTypeFree)
    particle1:setPosition(sx1, addy-XXL_getH(planeSp))
    particle1:setAnchorPoint(ccp(0.5,0))
    oLayer:addChild(particle1)
    XXL_setBF(particle1, GL_SRC_ALPHA, GL_ONE)

    local acArr=CCArray:create()
    local moveTo1=CCMoveTo:create(1+testTime,ccp(sx1, G_SH+XXL_getH(planeSp)+addy))
    acArr:addObject(moveTo1)
    local seq=CCSequence:create(acArr)
    particle1:runAction(seq)
    particle1:setScale(0.6)

    particle21 = CCParticleSystemQuad:create("public/xxl/xxl_eff_shui2.plist")
    particle21:setPositionType(kCCPositionTypeFree)
    particle21:setPosition(sx1, addy-XXL_getH(planeSp))
    particle21:setAnchorPoint(ccp(0.5,0))
    oLayer:addChild(particle21)
    XXL_setBF(particle21, GL_SRC_ALPHA, GL_ONE)

    local acArr=CCArray:create()
    local moveTo1=CCMoveTo:create(1+testTime,ccp(sx1, G_SH+XXL_getH(planeSp)+addy))
    acArr:addObject(moveTo1)
    local seq=CCSequence:create(acArr)
    particle21:runAction(seq)
    particle21:setScale(0.6)

    -- 2
    particle2 = CCParticleSystemQuad:create("public/xxl/xxl_eff_shui.plist")
    particle2:setPositionType(kCCPositionTypeFree)
    particle2:setPosition(sx, addy-XXL_getH(planeSp))
    particle2:setAnchorPoint(ccp(0.5,0))
    oLayer:addChild(particle2)
    XXL_setBF(particle2, GL_SRC_ALPHA, GL_ONE)

    local acArr=CCArray:create()
    local moveTo1=CCMoveTo:create(1+testTime,ccp(sx, G_SH+XXL_getH(planeSp)+addy))
    acArr:addObject(moveTo1)
    local seq=CCSequence:create(acArr)
    particle2:runAction(seq)
    particle2:setScale(1.2)

    particle22 = CCParticleSystemQuad:create("public/xxl/xxl_eff_shui2.plist")
    particle22:setPositionType(kCCPositionTypeFree)
    particle22:setPosition(sx, addy-XXL_getH(planeSp))
    particle22:setAnchorPoint(ccp(0.5,0))
    oLayer:addChild(particle22)
    XXL_setBF(particle22, GL_SRC_ALPHA, GL_ONE)

    local acArr=CCArray:create()
    local moveTo1=CCMoveTo:create(1+testTime,ccp(sx, G_SH+XXL_getH(planeSp)+addy))
    acArr:addObject(moveTo1)
    local seq=CCSequence:create(acArr)
    particle22:runAction(seq)
    particle22:setScale(1.2)

    -- 3
    local sx3=sx+XXL_getW(planeSp)*0.4
    particle3 = CCParticleSystemQuad:create("public/xxl/xxl_eff_shui.plist")
    particle3:setPositionType(kCCPositionTypeFree)
    particle3:setPosition(sx3, addy-XXL_getH(planeSp))
    particle3:setAnchorPoint(ccp(0.5,0))
    oLayer:addChild(particle3)
    XXL_setBF(particle3, GL_SRC_ALPHA, GL_ONE)

    local acArr=CCArray:create()
    local moveTo1=CCMoveTo:create(1+testTime,ccp(sx3, G_SH+XXL_getH(planeSp)+addy))
    acArr:addObject(moveTo1)
    local seq=CCSequence:create(acArr)
    particle3:runAction(seq)
    particle3:setScale(0.6)

    particle33 = CCParticleSystemQuad:create("public/xxl/xxl_eff_shui2.plist")
    particle33:setPositionType(kCCPositionTypeFree)
    particle33:setPosition(sx3, addy-XXL_getH(planeSp))
    particle33:setAnchorPoint(ccp(0.5,0))
    oLayer:addChild(particle33)
    XXL_setBF(particle33, GL_SRC_ALPHA, GL_ONE)

    local acArr=CCArray:create()
    local moveTo1=CCMoveTo:create(1+testTime,ccp(sx3, G_SH+XXL_getH(planeSp)+addy))
    acArr:addObject(moveTo1)
    local seq=CCSequence:create(acArr)
    particle33:runAction(seq)
    particle33:setScale(0.6)
end

function xxlFightSceneMag:zpEff()
    if self.zpIng==false then
        local function callFun()
            self.zpIng=false
        end
        self.zpIng=true
        local sx=XXL_getPx(self.sceneSp)
        local sy=XXL_getPx(self.sceneSp)
        local acArr = CCArray:create()
        acArr:addObject(CCMoveTo:create(0.04,ccp(sx+2,sy+3)))
        acArr:addObject(CCMoveTo:create(0.08,ccp(sx-2,sy-3)))
        acArr:addObject(CCMoveTo:create(0.04,ccp(sx,sy)))
        acArr:addObject(CCMoveTo:create(0.04,ccp(sx-2,sy-3)))
        acArr:addObject(CCMoveTo:create(0.08,ccp(sx+2,sy+3)))
        acArr:addObject(CCMoveTo:create(0.04,ccp(sx,sy)))
        acArr:addObject(CCCallFunc:create(callFun))
        self.sceneSp:runAction(CCSequence:create(acArr))
    end
end

function xxlFightSceneMag:getPw()
    local curChapter=xxlMag:ins():getCurChapter()+1
    local cfg=sxrpgCfg.checkpointList[curChapter]
    local key=cfg.random
    local zTime=G_getWeeTs(base.serverTime)
    local pw=math.ceil(zTime/key)
    print(".........ds.........")
    print(curChapter, key, zTime, pw)
    return pw
end

function xxlFightSceneMag:dispose()
    self.vo={}
    self.zpIng=false
    self.sceneSp=nil

    self.instance=nil
end
