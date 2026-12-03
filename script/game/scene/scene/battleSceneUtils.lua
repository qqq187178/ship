-- battleSceneUtils为了怎加战斗逻辑可读性，以及整合多个战斗场景，新加逻辑或优化整理后的逻辑集合到这里

battleSceneUtils={}

function battleSceneUtils:new(battleScene)
    local nc={
      -- hideTime=0,-- 被隐藏的次数
    }
    setmetatable(nc,self)
    self.__index=self

    nc.bs=battleScene
    nc.needShowShake = false

    -- 机甲相关
    nc.mechaInfo = nil -- 机甲信息数据
    nc.mechaReport = nil -- 机甲战斗数据
    nc.mechaMhReport = nil -- m4机甲燃烧伤害数据
    nc.mechaMarkTb = {{1,0},{1,0}} -- 机甲战斗数据已经展示过的标识,初始化为第1回合
    nc.mechaTb = {} -- 双方的机甲对象
    nc.mechaPos = 7 -- 机甲是7号位
    nc.mechaEnergyData = {} -- 机甲储能数据
    nc.mechaHuDun = {} --机甲m6护盾数据

    nc.zjKey = "ZJ"
    nc.zjKey2 = "CN"
    nc.fjKey = "FJ"

    nc:init()

    return nc
end 

function battleSceneUtils:dispose()
    self.needShowShake = false
    -- 机甲相关
    self.mechaInfo = nil 
    self.mechaReport = nil 
    self.mechaHuDun = {}
    self.mechaMarkTb = {{1,0},{1,0}}
    self.mechaTb = {} 
    self.mechaPos = 7
    if self.bs.initialData then
        self:dispose_airShip()
        self:disposeMecha()
    end
    self.bs = nil
    self = nil
end

function battleSceneUtils:init()
    if self.bs.initialData then
        self:init_airShip()
        self:initMecha()
    end
end

-- 战斗开场动画队列，战斗前的各种展示
function battleSceneUtils:showStartEffList()

    local function startBattleHandler()
        -- self.bs.startFire = true -- 此标识设为true，battleScene的tick才会走，战斗才能循环
        self:checkStartFire()
    end

    local function beforeBattleHandler()
        -- 第一回合开始之前，处理逻辑
        self:HHStart(startBattleHandler, 1)
    end

    local function poseidonCallBack()
        beforeBattleHandler()
    end

    local function mechaCallBack()
        self:showPoseidon(poseidonCallBack)
    end

    local function airShipCallBack()
        self:showMechaCome(mechaCallBack)
    end

    -- 先处理飞艇
    self:showEff_airShip(airShipCallBack)
end

function battleSceneUtils:setStartFire(able)
    self.bs.startFire = able 
end

function battleSceneUtils:showPoseidon(callback)
    if self.bs and self.bs.showPoseidonEff then
        self.bs:showPoseidonEff()
    end
    callback()
end


function battleSceneUtils:checkStartFire()
    --海神雕像 要延迟播放技能
    if self.bs.bfpSkill ~= nil and ((self.bs.bfpSkill[1] ~= nil and SizeOfTable(self.bs.bfpSkill[1]) > 0) or (self.bs.bfpSkill[2] ~= nil and SizeOfTable(self.bs.bfpSkill[2]) > 0)) then
        self:setStartFire(false)
    else
        self:setStartFire(true) 
    end
end

-- 回合开始前
function battleSceneUtils:HHStart(goOnFun, hhNum)
    local function goOnCallBack()
        if goOnFun then
            goOnFun()
        end
    end
    -- local function showMechaAttack()
    --     self:mechaAttackHandler(goOnCallBack)
    -- end
    if self:checkHasAirShipSkill_hhBeign(hhNum) == true then
        self:showAirShipSkillPanel(goOnCallBack, hhNum, true)
    else
        goOnCallBack()
    end
end

-- 回合结束后
function battleSceneUtils:HHOver(goOnFun, hhNum)
    local function goOnCallBack()
        self:HHStart(goOnFun, hhNum + 1)
    end
    local function mhSkilCallBack() -- m4机甲的技能燃烧舰队，回合结束时，需要统一掉一次血
        self:mhSkillHandler(goOnCallBack, hhNum)
    end
    local function showMechaAttack()
        self:mechaAttackHandler(mhSkilCallBack)
    end
    if self:checkHasAirShipSkill_hhOver(hhNum) == true then
        self:showAirShipSkillPanel(showMechaAttack, hhNum, false)
    else
        showMechaAttack()
    end
    local target1 = self:getBeAttackedMecha(1)
    local target2 = self:getBeAttackedMecha(2)
    if target1 then
        target1:checkML(hhNum)
        target1:hhOver()
    end
    if target2 then
        target2:checkML(hhNum)
        target2:hhOver()
    end

    for k,v in pairs(self.bs.allT1) do
        if v and v.hhOver then
            v:hhOver()
        end
    end
    for k,v in pairs(self.bs.allT2) do
        if v and v.hhOver then
            v:hhOver()
        end
    end
end

-- 判断某一回合开始前是不是有技能触发
function battleSceneUtils:checkHasAirShipSkill_hhBeign(hhNum)
    local hasSkill = false
    local lTb,rTb=self:getAirShipSkillTb(hhNum, true)
    if SizeOfTable(lTb) > 0 or SizeOfTable(rTb) > 0 then
        hasSkill = true
    end
    return hasSkill
end

-- 判断某一回合结束后是不是有技能触发
function battleSceneUtils:checkHasAirShipSkill_hhOver(hhNum)
    local hasSkill = false
    local lTb,rTb=self:getAirShipSkillTb(hhNum, false)
    if SizeOfTable(lTb) > 0 or SizeOfTable(rTb) > 0 then
        hasSkill = true
    end
    return hasSkill
end

-- 战争飞艇---- 战争飞艇---- 战争飞艇---- 战争飞艇---- 战争飞艇---- 战争飞艇---- 战争飞艇--

-- 显示飞艇技能展示，回合前的被动技能 hhNum第几回合  isPre回合前还是回合后
function battleSceneUtils:showAirShipSkillPanel(goOnFun, hhNum, isPre)
    local leftAirId,rightAirId=self:getAirShipId()
    local speedNum=self.bs.warSpeed
    local leftTb,righTb=self:getAirShipTb()
    local lTb,rTb=self:getAirShipSkillTb(hhNum, isPre)

    local lNeedShow=true -- lTb 用来控制没有技能生效的时候是否显示面板
    local rNeedShow=true

    if SizeOfTable(lTb) <= 0 then
        lNeedShow = false
    end

    if SizeOfTable(rTb) <= 0 then
        rNeedShow = false
    end

    local firstAttackSide = 0 -- 0 左侧先手 1 右侧先手
    if self.bs.playerData and self.bs.playerData[2][3] == 1 then --左边先手
        firstAttackSide = 0
    else
        firstAttackSide = 1
    end

    -- 播放展示面板的技能图标特效
    local function showIconEff(fTb, sid, skillIcon, iconScale, isSmall)
        local isShow=false
        for k,v in pairs(fTb) do
            if k==sid then
                isShow=true
            end
        end
        if isShow==false then
            do return end
        end

        local flickerScale = 1.2
        if isSmall == true then
            flickerScale = 1.0
        end

        G_addRectFlicker2(skillIcon, flickerScale/iconScale, flickerScale/iconScale, 1, "b", nil)
    end

    -- 播放技能本身特效
    local function showSkillEff(overEffFun, infoTb, fightTb, isLeft)
        local function callFun()
            overEffFun()
        end
        -- show effect

        local hasZJ = false --是否触发追击，追击相当于又进行了一轮攻击
        for k,v in pairs(fightTb) do
            for k2, v2 in pairs(v) do
                local skillIdData = Split(k, "_")
                local skillId = skillIdData and skillIdData[1]
                if skillId and skillId == "s8" then
                    -- 是否附带追击效果
                    hasZJ = (v2[5] and v2[5] == "es") and true or false
                end
            end
            self:showEff_airShipSkill(infoTb, k, v, isLeft, hhNum)
        end

        E_dealyFun(self.bs.airshipLayer, hasZJ and 4 or 2, callFun)
        
    end

    local function initContent(panel, skillTb, fTb, isLeft)
        -- 飞艇名字
        local showASID = leftAirId
        local nameLbPosY = G_getH(panel) - 22
        local nameLbPos = ccp(10, nameLbPosY)
        local nameLbAnchorCcp = ccp(0, 0.5)
        local nameLbColor = G_ColorWhite
        local descLbPos = ccp(G_getW(panel) - 40, nameLbPosY)
        local descLbAnchorCcp = ccp(1, 0.5)
        local descLbColor = ccc3(158, 255, 252)
        local iconBgPos = ccp(0, 0)
        local iconBgAnchorCcp = ccp(0, 0)
        if isLeft ~= true then
            showASID = rightAirId -- 飞艇名
            nameLbPos = ccp(G_getW(panel) - 10, nameLbPosY)
            nameLbAnchorCcp = ccp(1, 0.5)
            nameLbColor = ccc3(255, 219, 150)

            descLbPos = ccp(120, nameLbPosY) -- 技能性质描述
            descLbAnchorCcp = ccp(0, 0.5)
            descLbColor = ccc3(255, 219, 150)

            iconBgPos = ccp(G_getW(panel), 0) -- 技能背景
            iconBgAnchorCcp = ccp(1, 0)
        end
        local nameStr = warAirShipVoApi:getAirShipName(showASID)
        local nameLb = G_addLb(panel, nameLbPos, nameStr, G_getLS(24, 20), {anchorCcp=nameLbAnchorCcp, fColor=nameLbColor})
        -- 主动||被动的提示文本
        local descStr = isPre == true and getlocal("plane_skill_passive") or getlocal("plane_skill_active")
        local descLb = G_addLb(panel, descLbPos, descStr, G_getLS(20, 18), {anchorCcp=descLbAnchorCcp, fColor=descLbColor})

        -- 技能图标
        local iconBkg=G_addScale9Sp(panel, iconBgPos, "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(110, 100), {anchorCcp=iconBgAnchorCcp} )
        iconBkg:setOpacity(0)
        local beginX = 45
        if isLeft ~= true then
            beginX = G_getW(iconBkg) - 45
        end

        local quality=skillTb[1].cfg.quality
        local bgScale = 0.8
        local skillBkg=G_addSp(iconBkg, ccp(beginX, G_getH(iconBkg)/2), G_iconBkg_new_tb[quality], {anchorCcp=ccp(0.5,0.5), scale=bgScale})
        local iconSize = 80
        local skillIcon=G_addSp(skillBkg, G_getC(skillBkg), "warAirShip_hx_icon_"..skillTb[1].sid..".png", {anchorCcp=ccp(0.5,0.5)})
        local iconScale = iconSize/G_getW(skillIcon)/bgScale
        skillIcon:setScale(iconScale)
        showIconEff(fTb, skillTb[1].sid, skillIcon, iconScale)

        if isLeft ~= true then
            beginX = beginX - 75
        else
            beginX = beginX + 75
        end
        local smallIconScale = 0.6
        for i=1,4 do
            local sy = G_getH(iconBkg)/2
            local ssx=beginX + (i-1) * 65
            if isLeft ~= true then
                ssx=beginX - (i-1) * 65
            end
            local skillInfo=skillTb[i+1]

            local bgStr = "iconBg_gray.png"
            if skillInfo then
                local skillCfg = warAirShipVoApi:getCfgByPid(skillInfo.sid)
                bgStr =  G_iconBkg_new_tb[skillCfg.quality]
            end
            local bgSp=G_addSp(iconBkg, ccp(ssx,sy), bgStr, {anchorCcp=ccp(0.5, 0.5), scale=0.6})
            if skillInfo then
                -- 底图
                local skillIcon=G_addSp(iconBkg, ccp(ssx, sy), warAirShipStrengApi:getHxIconPic(skillInfo.sid), {anchorCcp=ccp(0.5,0.5), scale=0.6})
                local iconScale1 = 60/G_getW(skillIcon)/bgScale
                showIconEff(fTb, skillInfo.sid, skillIcon, iconScale1, true)
            end            
        end
    end

    local goOnFlag = false -- 敌我方都存在飞艇的时候战斗表现会有问题
    if leftAirId and lNeedShow then
        local leftPanelY = 280
        local leftPanel = G_addSp(self.bs.airshipLayer, ccp(0, leftPanelY), "airship_left_skillPanel.png", {anchorCcp=ccp(1,0.5), childNum=1} )
        leftPanel:setOpacity(0)

        local function removeLeftPanel()
            leftPanel:stopAllActions()
            leftPanel:removeAllChildrenWithCleanup(true)
            leftPanel:removeFromParentAndCleanup(true)
            leftPanel = nil
            if goOnFun and goOnFlag == false then
                goOnFun()
                goOnFlag = true
            end
        end
        local function overEffFun()
            local delay = CCDelayTime:create(1)
            local move = CCMoveTo:create(0.2/speedNum, ccp(0, leftPanelY))
            local compfunc = CCCallFunc:create(removeLeftPanel)
            local sArr =CCArray:create()
            sArr:addObject(delay) -- 延时
            sArr:addObject(move) -- 移动
            sArr:addObject(compfunc) -- 移除
            local seq = CCSequence:create(sArr)
            leftPanel:runAction(seq)
        end
        local function startEffFun()
            showSkillEff(overEffFun, leftTb, lTb, true)
        end

        local function moveEndFunc()
            initContent(leftPanel, leftTb, lTb, true)
            startEffFun()
        end

        local function delayEnd()
            -- 技能板子进入的效果
            self:showEff_skillBg(leftPanel, ccp(G_getW(leftPanel), leftPanelY), 0.37/speedNum, moveEndFunc)
            -- 左侧技能底板光效
            self:showEff_skillBgLight(self.bs.airshipLayer, ccp(0, 0.5), ccp(0, leftPanelY), true)    
        end

        local leftDelayTime = 0
        if firstAttackSide == 1 and leftAirId and rightAirId then -- 右侧先手
            leftDelayTime = 1
        end

        local delay = CCDelayTime:create(leftDelayTime) -- 延时
        local delayEndFunc = CCCallFunc:create(delayEnd)-- 回调
        local leftSeq = G_getActionSequence({delay, delayEndFunc})
        leftPanel:runAction(leftSeq) 
    end
    
    if rightAirId and rNeedShow then
        local rightPanelY = G_SH - 250
        local rightPanel = G_addSp(self.bs.airshipLayer, ccp(G_SW, rightPanelY), "airship_right_skillPanel.png", {anchorCcp=ccp(0,0.5)} )
        local function removeRightPanel()
            rightPanel:stopAllActions()
            rightPanel:removeAllChildrenWithCleanup(true)
            rightPanel:removeFromParentAndCleanup(true)
            rightPanel = nil
            if leftAirId and needShowSkill_left then
            else
                if goOnFun and goOnFlag == false then
                    goOnFun()
                    goOnFlag = true
                end
            end
        end
        local function overEffFun()
            local delay = CCDelayTime:create(1)
            local move = CCMoveTo:create(0.2/speedNum, ccp(0, rightPanelY))
            local compfunc = CCCallFunc:create(removeRightPanel)
            local sArr =CCArray:create()
            sArr:addObject(delay) -- 延时
            sArr:addObject(move) -- 移动
            sArr:addObject(compfunc) -- 移除
            local seq = CCSequence:create(sArr)
            rightPanel:runAction(seq)
        end
        local function startEffFun()
            showSkillEff(overEffFun, righTb, rTb)
        end
        -- 技能板子进入的效果
        local function moveEndFunc()
            initContent(rightPanel, righTb, rTb, false)
            startEffFun()
        end
        local function delayEnd()
            self:showEff_skillBg(rightPanel, ccp(G_SW - G_getW(rightPanel), rightPanelY), 0.07/speedNum, moveEndFunc)
            -- 右侧技能底板光效
            self:showEff_skillBgLight(self.bs.airshipLayer, ccp(1, 0.5), ccp(G_SW, rightPanelY), false)
        end
        local rightDelayTime = 0
        if firstAttackSide == 0 and leftAirId and rightAirId then -- 左侧先手
            rightDelayTime = 1
        end
        local delay = CCDelayTime:create(rightDelayTime) -- 延时
        local delayEndFunc = CCCallFunc:create(delayEnd)-- 回调
        local rightSeq = G_getActionSequence({delay, delayEndFunc})
        rightPanel:runAction(rightSeq) 
    end
end

-- 技能慢板展示的动画
function battleSceneUtils:showEff_skillBg(effSp, targetPos, moveTime, callBackFunc)
    if effSp then
        -- local delay = CCDelayTime:create(delayTime) -- 延时
        local move = CCMoveTo:create(moveTime, targetPos) -- 位移
        local fade = CCFadeTo:create(moveTime, 255)-- 淡入
        local moveEndFunc = CCCallFunc:create(callBackFunc)-- 回调
        local spawn = G_getActionSpawn({move,fade})
        local seq = G_getActionSequence({spawn, moveEndFunc})
        effSp:runAction(seq) 
    end
end

-- 飞艇释放技能时的光效动画
function battleSceneUtils:showEff_skillBgLight(parent, anchorCcp, pos, isLeft)
    local picName = "airShipAttack_leftSkillEff_"
    local delayTime = 0.47
    if isLeft ~= true then
        delayTime = 0.17
        picName = "airShipAttack_rightSkillEff_"
    end
    local frame,animation
    local animArr=CCArray:create()
    for i = 1, 13 do
        frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName..i..".png")
        if frame then
           animArr:addObject(frame)
        end
    end
    local sp = CCSprite:createWithSpriteFrameName(picName.."1.png")
    sp:setAnchorPoint(anchorCcp)
    sp:setPosition(pos)
    sp:setScale(2.0)

    -- G_setBlendFunc(sp,GL_SRC_ALPHA,GL_ONE)
    -- G_setBlendFunc(sp,GL_ONE,GL_ONE)
    parent:addChild(sp, 2)
    animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(0.05)

    local function callbackFun( ... )
        if sp and tolua.cast(sp, "CCSprite") then
            sp:stopAllActions()
            sp:removeFromParentAndCleanup(true)
            sp=nil
        end
    end
    local delay = CCDelayTime:create(delayTime)
    local animate=CCAnimate:create(animation)
    local compfunc = CCCallFunc:create(callbackFun)
    local sArr =CCArray:create()
    sArr:addObject(delay) -- 延时
    sArr:addObject(animate) -- 序列帧
    sArr:addObject(compfunc) -- 移除
    local seq = CCSequence:create(sArr)
    sp:runAction(seq)
end

-- 根据技能id展示对应的技能特效 skillId -- 技能ID  tankPos -- 生效在哪些船身上
function battleSceneUtils:showEff_airShipSkill(asInfo, skillIdStr, skillInfo, isLeft, hhNum)
    local delayTime = 0
    local skillIdData = Split(skillIdStr, "_")
    local skillId = skillIdData[1]
    local skillEffTime = skillIdData[2] -- 技能可以生效的次数
    for k, v in pairs(skillInfo) do
        local function continueFunc()
            local targetTank
            local posIndex = tonumber(v[2]) -- 生效的船的位置 || s7技能对应的护盾初始层数 
            local hurtValue = tonumber(v[3]) -- 造成的伤害值
            local leftn = tonumber(v[4]) -- 剩余船的数量
            -- 对敌方随机1个单位进行攻击，造成10%飞艇伤害，并有10%几率麻痹攻击目标1回合，每3回合触发一次（被麻痹的队伍无法进行任何攻击，跳过回合
            if skillId == "s1" then
                -- 是否附带麻痹效果
                local isParalysed = (v[5] == "bf") and true or false
                if isLeft == true then
                    targetTank = self.bs.allT1[posIndex]
                else
                    targetTank = self.bs.allT2[posIndex]
                end
    
                if targetTank then
                    local function attackEnd()
                        -- 电击效果
                        if isParalysed == true then
                            targetTank:animationCtrlByType("BF")
                        end
                    end
                    targetTank:beAttacked(0.5/self.bs.warSpeed, 1, 23, hurtValue.."-"..(leftn), nil, nil, nil, nil, 1, nil, nil, nil, nil, nil, nil,{isZzft=true, effectEndCallback=attackEnd})
                    self:setShakeStatus(true)
                    self.bs:mapShake()
                end
            -- 对敌方随机攻击x次，每次造成10%飞艇伤害，攻击造成伤害效果每次提升5%，提升效果最多不超过50%
            elseif skillId == "s2" then
                if isLeft == true then
                    targetTank = self.bs.allT1[posIndex]
                else
                    targetTank = self.bs.allT2[posIndex]
                end
                if targetTank then
                    targetTank:beAttacked(0.5/self.bs.warSpeed, 1, 23, hurtValue.."-"..(leftn), nil, nil, nil, nil, 1, nil, nil, nil, nil, nil, nil,{isZzft=true})
                    self:setShakeStatus(true)
                    self.bs:mapShake()
                end
            -- 回合开始前对我方随机1个单位增加伤害转移，此单位每次攻击获得1层转移印记，最多叠加2层。每层印记提升自身x%的攻击。若单次受到伤害超过初始最大生命的25%时，抵消一层印记，并使该伤害减少50%
            elseif skillId == "s3" then
                -- 伤害转移印记的层数上限
                local maxImprintNum = 0
                local s3Lv = 0
                local s3Cfg
                local leftTb,righTb=self:getAirShipTb()
    
                if isLeft == true then
                    targetTank = self.bs.allT2[posIndex]
                    if leftTb[1] and leftTb[1].sid == "s3" then
                        s3Lv = leftTb[1].level
                        s3Cfg = leftTb[1].cfg
                    end
                else
                    targetTank = self.bs.allT1[posIndex]
                    if righTb[1] and righTb[1].sid == "s3" then
                        s3Lv = righTb[1].level
                        s3Cfg = righTb[1].cfg
                    end
                end
    
                if s3Lv > 0 and s3Cfg then
                    maxImprintNum = s3Cfg.value[s3Lv][4]
                    local curS3Num = targetTank.asSkillInfo[skillId].imprintNum or 0 -- 当前叠加的层数
                    targetTank.asSkillInfo[skillId]={isLeft=isLeft, imprintNum=math.min(curS3Num+1, maxImprintNum), maxImprintNum=maxImprintNum}
                end
    
                -- 绿色圈圈
                if targetTank then
                    targetTank:animationCtrlByAsSkill({skillId = skillId})
                    targetTank.asSkillInfo[skillId].hhNum=hhNum
                end
            -- 对敌方随机1个单位进行攻击，造成10%飞艇伤害，并增加1层烈火印记，每层标记使其受到伤害提升0.2%,
            elseif skillId == "s4" then 
                if isLeft == true then
                    targetTank = self.bs.allT1[posIndex]
                else
                    targetTank = self.bs.allT2[posIndex]
                end
    
                if targetTank then
    
                    local hasImprint = (v[5] == "fc") and true or false
                    if hasImprint then
                        -- 烈火印记
                        local maxImprintNum = 10 -- 印记最大层数 todo
                        local curS3Num = targetTank.asSkillInfo[skillId].imprintNum or 0 -- 当前烈火印记叠加的层数
                        targetTank.asSkillInfo[skillId]={imprintNum=math.min(curS3Num+1, maxImprintNum), maxImprintNum=maxImprintNum}
                    end
    
                    local function attackEnd()
                        if hasImprint then
                            targetTank:animationCtrlByAsSkill({skillId = skillId})
                        end
                    end
                    targetTank:beAttacked(0.5/self.bs.warSpeed, 1, 23, hurtValue.."-"..(leftn), nil, nil, nil, nil, 1, nil, nil, nil, nil, nil, nil,{isZzft=true, effectEndCallback=attackEnd})
                    self:setShakeStatus(true)
                    self.bs:mapShake()
                end
            -- 回合开始前为我方随机1个单位增加荆棘甲板，获得荆棘甲板的舰船接下来1次受到伤害损失部队时，返还其受到伤害的5%给攻击部队（最高不超过受到攻击的舰船初始基础攻击力的1000%）
            elseif skillId == "s5" then
                if isLeft == true then
                    targetTank = self.bs.allT2[posIndex]
                else
                    targetTank = self.bs.allT1[posIndex]
                end
                -- 红色圈圈
                if targetTank then
                    targetTank:animationCtrlByAsSkill({skillId = skillId})
                    targetTank.asSkillInfo[skillId].hasImprint=true
                end
            -- 对敌方随机攻击{1}-{xxx}次，单次造成{3}%飞艇伤害。每攻击1次，我方全体战舰{5}增加{4}%，每次触发技能则重置加成效果。每{6}回合触发一次技能
            elseif skillId == "s6" then
                -- 被攻击的目标
                if isLeft == true then
                    targetTank = self.bs.allT1[posIndex]
                else
                    targetTank = self.bs.allT2[posIndex]
                end
                if targetTank then
                    targetTank:beAttacked(0.5/self.bs.warSpeed, 1, 23, hurtValue.."-"..(leftn), nil, nil, nil, nil, 1, nil, nil, nil, nil, nil, nil,{isZzft=true})
                    self:setShakeStatus(true)
                    self.bs:mapShake()
                end
            -- 回合前，为全体舰队生成一个防护罩，该防护罩为{1}层，每一层有{2}%概率可以抵挡1次真实伤害，是否抵消伤害都将消耗一层。当受到伤害大于自身生命上限的{3}%时，则护盾最多只能抵挡{4}%伤害。每{5}回合触发一次技能
            elseif skillId == "s7" then
                local maxImprintNum = posIndex
                if isLeft == true then
                    self.bs.airShipS7[1]=maxImprintNum
                else
                    self.bs.airShipS7[2]=maxImprintNum
                end

                -- 护盾展示
                if self.bs then
                    self.bs:addWholeSkillEff(isLeft, {sid=skillId})
                end
            elseif skillId == "s8" then
                -- 对敌方全体战舰进行攻击
                if isLeft == true then
                    targetTank = self.bs.allT1[posIndex]
                else
                    targetTank = self.bs.allT2[posIndex]
                end

                -- 是否附带追击效果
                local isParalysed = (v[5] == "es") and true or false
                if targetTank then
                    if isParalysed then
                        E_dealyFun(sceneGame, 0.5, function()
                            if targetTank then
                                targetTank:animationCtrlByType("es", nil, nil, nil, nil, function()
                                    if targetTank and self.bs and self.bs.warSpeed then
                                        targetTank:beAttacked(0.5/self.bs.warSpeed, 1, 23, hurtValue.."-"..(leftn), nil, nil, nil, nil, 1, nil, nil, nil, nil, nil, nil,{isZzft=true})
                                        self:setShakeStatus(true)
                                        self.bs:mapShake()
                                    end
                                end)
                            end
                        end)
                    else
                        targetTank:beAttacked(0.5/self.bs.warSpeed, 1, 23, hurtValue.."-"..(leftn), nil, nil, nil, nil, 1, nil, nil, nil, nil, nil, nil,{isZzft=true})
                        self:setShakeStatus(true)
                        self.bs:mapShake()
                    end
                    delayTime = delayTime + 0.5 + 0.5
                end
            elseif skillId == "s9" then
                -- 虚空效果，免疫2次伤害
                local isParalysed = (v[2] == "et") and true or false
                if isParalysed then
                    local tix = tonumber(v[3])
                    local num = tonumber(v[4])
                    if isLeft == true then
                        targetTank = self.bs.allT2[tix]
                    else
                        targetTank = self.bs.allT1[tix]
                    end
                    if targetTank then
                        targetTank.asSkillInfo[skillId]={imprintNum=num}
                        targetTank:animationCtrlByAsSkill({skillId = skillId})
                    end
                end
            elseif skillId == "s10" then
                if isLeft == true then
                    targetTank = self.bs.allT1[posIndex]
                else
                    targetTank = self.bs.allT2[posIndex]
                end

                if targetTank then
                    targetTank:beAttacked(0.5/self.bs.warSpeed, 1, 23, hurtValue.."-"..(leftn), nil, nil, nil, nil, 1, nil, nil, nil, nil, nil, nil,{isZzft=true})
                    E_dealyFun(targetTank.sprite, 1.5/self.bs.warSpeed, function()
                        self:setShakeStatus(true)
                        self.bs:mapShake()
                        if v[5] then
                            targetTank:animationCtrlByAsSkill({skillId="s10", imprintNum=tonumber(v[6] or 0), isXuRuo=v[5]=="ev"})
                        end
                    end)
                    delayTime = delayTime + 0.5 + 0.5
                end
            elseif skillId == "s11" then
                if isLeft == true then
                    targetTank = self.bs.allT2[posIndex]
                else
                    targetTank = self.bs.allT1[posIndex]
                end

                if targetTank and v[4] then
                    targetTank:animationCtrlByAsSkill({skillId="s11", imprintNum=tonumber(v[4]), hdNum=tonumber(v[5]) or 0})
                    delayTime = delayTime + 0.5 + 0.5
                end
            -- 回合开始前对我方随机1个***单位增加致死免疫，当此单位受到致死伤害时，有x%概率免疫本次伤害，且接下来受到的n次伤害降低y%，每场战斗最多免疫1次伤害，每3回合触发一次
            elseif skillId == "s106" or skillId == "s107" or skillId == "s108" or skillId == "s109" or skillId == "s110" then
                if isLeft == true then
                    targetTank = self.bs.allT2[posIndex]
                else
                    targetTank = self.bs.allT1[posIndex]
                end
                -- 红色圈圈
                if targetTank then
                    local leftTime = skillEffTime
                    targetTank:animationCtrlByAsSkill({skillId = skillId, leftTime = leftTime, totalEffTime=skillEffTime})
                    targetTank.asSkillInfo[skillId].leftSkillEffTime=tonumber(skillEffTime)
                    targetTank.asSkillInfo[skillId].totalSkillTime=tonumber(skillEffTime)
                    -- targetTank:animationCtrlByType("FA")
                end
            -- 回合开始前对我方随机1个单位增加斗志激昂，当此单位攻击未命中或造成暴击时，增加1层斗志印记，最多叠加10层，每1层印记提升自身下%的攻击力，每5回合触发1次
            elseif skillId == "s111" or skillId == "s112" or skillId == "s113" or skillId == "s114" or skillId == "s115" then
                if isLeft == true then
                    targetTank = self.bs.allT2[posIndex]
                else
                    targetTank = self.bs.allT1[posIndex]
                end
                if targetTank then
                    targetTank:animationCtrlByAsSkill({skillId = skillId})
                end
            end
            -- 如果是抵消一次攻击护盾，通知取消护盾
            if (v[5] and string.find(v[5], "EW")) or (v[7] and string.find(v[7], "EW")) then
                if isLeft == true then
                    targetTank = self.bs.allT1[posIndex]
                else
                    targetTank = self.bs.allT2[posIndex]
                end
                if targetTank then
                    targetTank:animationCtrlByType("EW")
                end
            end
        end
        delayTime = delayTime + 0.3
        E_dealyFun(self.bs.airshipLayer, delayTime, continueFunc)
    end
    if skillId == "s6" then
        -- 己方全体的一个效果
        local selfTankTb = self.bs.allT1
        if isLeft == true then
            selfTankTb = self.bs.allT2
        end
        for i=1, #selfTankTb, 1 do
            if selfTankTb[i] ~= nil and selfTankTb[i].isSpace == false then
                selfTankTb[i]:animationCtrlByAsSkill({skillId = skillId})
            end
        end
    end
end

function battleSceneUtils:getShakeStatus()
    return self.needShowShake
end

function battleSceneUtils:setShakeStatus(flag)
    self.needShowShake = flag
end

-- 飞艇入场动画
function battleSceneUtils:showEnterSceneEff(asInfo, isLeft, parent, callBackFunc)
    local showSp
    local airShipId = asInfo[1]
    local skinId = asInfo[2]
    if asInfo[2] == nil or asInfo[2] == "" then
        skinId = nil
    end
    if isLeft == true then
        -- 大飞艇
        local airshipSpBig = G_showAirShip(airShipId, true, true, nil, nil, nil, nil, {useParam=true, skinId=skinId})
        local scale1 = 2.5
        airshipSpBig:setScale(scale1)
        airshipSpBig:setAnchorPoint(ccp(1, 1))
        airshipSpBig:setPosition(100, 100)
        parent:addChild(airshipSpBig, 101)
        local function removeSp()
            if airshipSpBig then
                airshipSpBig:removeAllChildrenWithCleanup(true)
                airshipSpBig = nil
            end
        end

        local targetPos = ccp(G_SW + G_getW(airshipSpBig)*scale1, 345 + G_getH(airshipSpBig)*scale1)
        local move = CCMoveTo:create(0.5, targetPos) -- 位移
        local moveEnd = CCCallFunc:create(removeSp)-- 回调
        local seq = G_getActionSequence({move, moveEnd})
        airshipSpBig:runAction(seq) 

        -- 小飞艇
        local moveTime = 0.73
        local targetPos1 = ccp(500,200)
        local airshipSpSmall = G_showAirShip(airShipId, true, nil, nil, nil, nil, nil, {useParam=true, skinId=skinId})
        airshipSpSmall:setScale(0.5)
        airshipSpSmall:setPosition(ccp(420, 180))
        airshipSpSmall:setOpacity(0)
        parent:addChild(airshipSpSmall, 100)

        local move1 = CCMoveTo:create(moveTime, targetPos1) -- 位移
        local fade = CCFadeTo:create(moveTime, 255)-- 淡入
        local moveEndFunc = CCCallFunc:create(callBackFunc)-- 回调
        local spawn = G_getActionSpawn({move1,fade})
        local seq1 = G_getActionSequence({spawn, moveEndFunc})
        airshipSpSmall:runAction(seq1)
        showSp = airshipSpSmall
    else
        local airshipSp = G_showAirShip(airShipId, nil, nil, nil, nil, nil, nil, {useParam=true, skinId=skinId})
        airshipSp:setScale(0.5)
        airshipSp:setAnchorPoint(ccp(0.5, 0.5))
        airshipSp:setPosition(320, G_SH-170)
        parent:addChild(airshipSp, 101)

        local targetPos = ccp(140, G_SH-230)
        local move = CCMoveTo:create(0.37, targetPos) -- 位移
        local moveEndFunc = CCCallFunc:create(callBackFunc)-- 回调
        local seq = G_getActionSequence({move, moveEndFunc})
        airshipSp:runAction(seq)

        showSp = airshipSp
    end
    return showSp
end

function battleSceneUtils:showEff_airShip(callback)

    if self:isOpen_airShip() == false then
        callback()
        do return end
    end

    local function showHandler(aInfo, isLeft, endFlag)
        local shipSp
        local function overFunLeft()
            if shipSp then
                self:addMoveAction(shipSp)
            end
            if endFlag == true then
                callback()
            end
        end
        shipSp = self:showEnterSceneEff(aInfo, isLeft, self.bs.airshipLayer, overFunLeft)
    end

    local leftAirId, rightAirId = self:getAirShipId()
    local asInfo_l, asInfo_r = self:getAirShipInfo()
    if leftAirId and rightAirId then
        showHandler(asInfo_l, true)
        showHandler(asInfo_r, false, true)
    elseif leftAirId then
        showHandler(asInfo_l, true, true)
    elseif rightAirId then
        showHandler(asInfo_r, false, true)
    else
        callback()
    end
end

-- 上下浮动
function battleSceneUtils:addMoveAction(airshipSp)
    local posx, posy = airshipSp:getPosition()
    local delay = CCDelayTime:create(math.random() * 2)
    local moveto = CCMoveTo:create(1.0, ccp(posx, posy + 10))
    local moveback = CCMoveTo:create(1.0, ccp(posx, posy))
    local moveArr = CCArray:create()
    moveArr:addObject(delay)
    moveArr:addObject(moveto)
    moveArr:addObject(moveback)
    local moveSeq = CCSequence:create(moveArr)
    airshipSp:runAction(CCRepeatForever:create(moveSeq))
end

-- 是否开启飞艇
function battleSceneUtils:isOpen_airShip()
    local hasASData = false
    if self.asinfo ~= nil and self.asinfo[1] and self.asinfo[2] and (self.asinfo[1][1] ~= nil or self.asinfo[2][1] ~= nil) then
        hasASData = true
    end
    return hasASData
end

-- 获取双方飞艇id
function battleSceneUtils:getAirShipId()
    return self.asinfo[1][1], self.asinfo[2][1]
end

-- 双方装配的飞艇信息
function battleSceneUtils:getAirShipInfo()
    return self.asinfo[1], self.asinfo[2]
end

-- 获取双方飞艇详情
function battleSceneUtils:getAirShipTb()
    local leftAirId,rightAirId=self:getAirShipId()
    local leftTb,righTb

    if leftAirId then
        local lInfo=self.asinfo[1]
        local skillId=lInfo[5][1]
        leftTb={}
        leftTb[1]={sid=skillId, level=lInfo[5][2], cfg=airshipCfg.talent[skillId]}
        for k,v in pairs(lInfo[4]) do
            leftTb[k+1]={sid=v[1], level=v[2], cfg=airshipCfg.skill[v[1]]}
        end
    end
    if rightAirId then
        local rInfo=self.asinfo[2]
        local skillId=rInfo[5][1]
        righTb={}
        righTb[1]={sid=skillId, level=rInfo[5][2], cfg=airshipCfg.talent[skillId]}
        for k,v in pairs(rInfo[4]) do
            righTb[k+1]={sid=v[1], level=v[2], cfg=airshipCfg.skill[v[1]]}
        end
    end
    
    return leftTb,righTb
end

-- 获取双方飞艇技能释放数据
function battleSceneUtils:getAirShipSkillTb(hhNum, isPre)
    -- 回合前{sid_1-idx, sid-idx} 回合后{sid_1-idx-attNum-shipNum,}
    -- 整理数据格式
    local function getData(dataTb)
        if dataTb then
            local aTb={}
            for k,v in pairs(dataTb) do
                local sTb=Split(v,"-")
                if aTb[sTb[1]]==nil then
                    aTb[sTb[1]]={}
                end
                table.insert(aTb[sTb[1]], sTb)
            end
            return aTb
        end
    end

    local hhTb=self.fData[hhNum]
    local pNum=isPre==true and 1 or 2
    local lTb = {}
    local rTb = {}

    if hhTb and hhTb ~= -1 then -- 没有技能释放的时候用-1占位
        if hhTb and hhTb[1] and hhTb[1][pNum] and hhTb[1][pNum] ~= -1 then
            lTb=getData(hhTb[1][pNum])
        end
    
        if hhTb and hhTb[2] and hhTb[2][pNum] and hhTb[2][pNum] ~= -1 then
            rTb=getData(hhTb[2][pNum])
        end
    end

    return lTb,rTb
end

-- 初始化战争飞艇
function battleSceneUtils:init_airShip()
    -- {{第一回合{ 左边{"回合前"{sid_idx, sid_idx}},{sid_idx_attNum_shipNum, "回合后"}},{"敌方"}},{"第二回合"}}
    self.fData=self.bs.initialData.data.report.d.asreport or {}
    -- self.fData={{{{"s1_1","s1_2","s2_0"},{"s101_2_100_99999","s101_2_100_99999", }},{}}, }

    -- {{id，皮肤id，改造等级，{携带武器}，{天赋ID，天赋等级}},{右侧}}
    self.asinfo=self.bs.initialData.data.report.d.asinfo or {}
    -- self.asinfo={{"a3","1", 1, {{"s101",2}, {"s102",3}}, {"s1", 2}}, {"a4", "1", 2, {}, {"s2", 1}}}
    if self:isOpen_airShip()==false then
        do return end
    end
    G_addFlickerPlist()
    warAirShipTroopsVoApi:addRes(self.asinfo)
end

-- 注销战争飞艇
function battleSceneUtils:dispose_airShip()
    if self:isOpen_airShip()==false then
        do return end
    end
    G_removeFlickerPlist()
    warAirShipTroopsVoApi:removeRes(self.asinfo)
end

-- 战争飞艇---- 战争飞艇---- 战争飞艇---- 战争飞艇---- 战争飞艇---- 战争飞艇---- 战争飞艇--

---------------------------- 灭世机甲 ----------------------------

-- 是否显示机甲
function battleSceneUtils:isOpenMecha()
    local bRet = false
    local id1, id2 = self:getMechaId()
    if id1 or id2 then
        bRet = true
    end
    return bRet
end

-- 初始化双方的机甲
function battleSceneUtils:initMecha()
    -- 双方机甲数据
    self.mechaInfo = self.bs.initialData.data.report.d.mechainfo
    -- 双方机甲战斗数据
    self.mechaReport = self.bs.initialData.data.report.d.mechareport
    -- m4机甲技能燃烧伤害数据
    self.mechaMhReport = self.bs.initialData.data.report.d.mechartMh
    -- m5机甲技能翠绿印记数据
    self.mechaYjReport = self.bs.initialData.data.report.d.mechaRtYJ
    -- m5机甲每次行动时造成当前生命的真实伤害
    self.mechaBefinfo = self.bs.initialData.data.report.d.befinfo
    -- 机甲m6护盾数据
    self.mechaHuDun = self:checkMechaHD(self.bs.initialData.data.report.d.mechaHuDun)
    
    if self:isOpenMecha()==false then
        do return end
    end
    G_ap("public/mecha/fight/mecha_battle")
    mechaVoApi:loadBattleMechaImage(self.mechaInfo)
    require "luascript/script/game/scene/tank/battleMecha"
    -- area: 前端与后端是反的 前端 1=防守方（右侧） 2=进攻方（左侧）
    for area = 1, 2, 1 do
        local info = self:getMechaInfo(area)
        if info and #info > 0 then
            -- energyMax（mechaInfo 第五位） m3储能的能量上限，其他机甲默认是0
            local params = {bs=self.bs, area=area, mechaId=info[1], hp=info[4], energyMax=info[5], parent=self.bs.mechaLayer, bsUtils=self}
            local mecha = battleMecha:new(params)
            mecha:init()
            self.mechaTb[area] = mecha
        end
    end
end

--  处理护盾信息，方便后面读取
-- 回合-进攻或防守1或2-1号位-2号位-3号位-4号位-5号位-6号位-7号位 机甲
function battleSceneUtils:checkMechaHD(hdTb)
    print("护盾信息....")
    G_dayin(hdTb)
    local hdInfoTb = {}
    if hdTb then
        for k,v in pairs(hdTb) do
            local tb = Split(v, "-")
            print("aaa....", k, v)
            G_dayin(tb)
            local hhNum = tonumber(tb[1])
            local area = tonumber(tb[2])
            if hdInfoTb[hhNum]==nil then
                hdInfoTb[hhNum] = {{},{}}
            end
            for i=1,7 do
                hdInfoTb[hhNum][area][i] = tb[i+2]
            end
        end
    end
    
    return hdInfoTb
end

-- 注销机甲
function battleSceneUtils:disposeMecha()
    if self:isOpenMecha()==false then
        do return end
    end
    G_rp("public/mecha/fight/mecha_battle")
    mechaVoApi:removeBattleMechaImage(self.mechaInfo)
end

function battleSceneUtils:getMechaInfo(area)
    -- 后端数据跟前端area是反的
    if self.mechaInfo and self.mechaInfo[3-area] then
        return self.mechaInfo[3-area]
    end
end

-- 获取双方机甲id
function battleSceneUtils:getMechaId()
    local id1, id2 = nil, nil
    if self.mechaInfo then
        if self.mechaInfo[1] and self.mechaInfo[1][1] then
            id1 = self.mechaInfo[1][1]
        end
        if self.mechaInfo[2] and self.mechaInfo[2][1] then
            id2 = self.mechaInfo[2][1]
        end
    end
    return id1, id2
end

function battleSceneUtils:showMechaCome(callback)

    if self:isOpenMecha() == false then
        callback()
        do return end
    end

    local function showHandler(area, endFlag)
        local function overFunLeft()
            if endFlag == true then
                callback()
            end
        end
        if self:getAttackMecha(area) then
            self:getAttackMecha(area):showComeAction(overFunLeft)
        end
    end

    local mechaId1, mechaId2 = self:getMechaId()
    if mechaId1 and mechaId2 then
        showHandler(1) 
        showHandler(2, true) 
    elseif mechaId1 then
        showHandler(2, true) -- 进攻方 左侧2
    elseif mechaId2 then
        showHandler(1, true)-- 防守方 右侧1
    else
        callback()
    end
end

-- function battleSceneUtils:checkMechaDataMark(hhNum,area,pos)
--     local key = hhNum..area..pos -- 回合数 左右侧 几号位 拼成key，用来判断是否已经播放过这次攻击
--     if self.mechaMarkTb[key] == 1 then
--         return true
--     end
--     return false
-- end

-- function battleSceneUtils:markMechaData(hhNum,area,pos)
--     -- 前后端 area是反的。。。
--     self.mechaMarkTb[hhNum..area..pos] = 1
-- end

-- 检查此条数据是否已经被播放
function battleSceneUtils:getMechaDataCursor(hhNum,area)
    local cursor = 0
    local tmp = self.mechaMarkTb[area]
    -- 如果当前值大于hhNum，则返回空，不能取数据
    if tmp[1] > hhNum then
        return nil
    elseif tmp[1] == hhNum then -- 当前值与hhNum一样，则返回当前的游标，当前值与hhNum不一样，则直接返回0
        cursor = tmp[2]
    end
    return cursor
end

-- 记录数据播放位置
function battleSceneUtils:markMechaData(hhNum,area,cur)
    local tmp = self.mechaMarkTb[area]
    -- 如果当前值小于hhNum，则更新回合数和游标
    if tmp[1] < hhNum then
        self.mechaMarkTb[area] = {hhNum, cur}
    elseif tmp[1] == hhNum then -- 当前值与hhNum一样，则更新游标
        self.mechaMarkTb[area][2] = cur
    end
end

-- 获取机甲攻击数据
-- isCheck: 检测数据，只需要判断是否还有未播放的数据，不会将数据标识未已播放
-- extraKey: 额外攻击（追击，反击）若extraKey非空，则所取数据必须包含extraKey，但是isCheck为true时，无需判断extraKey，因为检测数据只需判断是否还有数据未处理
function battleSceneUtils:getMechaAttackData(area,pos,hh,isCheck,extraKey)
    local bRet = {}
    local hhNum = hh or self.bs.hhNum
    local serverArea = 3 - area -- 前后端的area是反的
    -- print("#test# getMechaAttackData :",hhNum,serverArea,pos)
    -- if self:checkMechaDataMark(hhNum,serverArea,pos) == false then
    --     if isCheck ~= true then
    --         self:markMechaData(hhNum,serverArea,pos)
    --     end
        -- print("#test# mechaReport",hhNum,serverArea,pos,self.mechaReport[hhNum])
        if self.mechaReport and self.mechaReport[hhNum] then
            -- print("#test# mechaReport",hhNum,serverArea,pos,isCheck,extraKey)
            local cursor = self:getMechaDataCursor(hhNum,serverArea)
            -- print("#test# cursor",cursor)
            if cursor ~= nil then
                local dataStr = self.mechaReport[hhNum][serverArea]
                local len = #dataStr
                local posTmp = tostring(pos)
                for i = cursor + 1, len, 1 do
                    local v = dataStr[i]
                    -- print("#test# 取战报数据",i,v,posTmp)
                    if v == nil then -- 没有数据了
                        do break end
                    end
                    if string.sub(v,1,1) == posTmp then
                        if extraKey ~= nil then -- 额外攻击
                            local tmp = string.find(v, extraKey)
                            if tmp then
                                -- 如果是检测，则直接返回数据，不标识
                                if isCheck == true then
                                    table.insert(bRet, v)
                                    do break end
                                end
                                self:markMechaData(hhNum,serverArea,i)
                                table.insert(bRet, v)
                            else
                                do break end
                            end
                        else -- 普通攻击
                            -- 如果是检测，则直接返回数据
                            if isCheck == true then
                                table.insert(bRet, v)
                                do break end
                            end
                            -- 是否有反击或追击
                            if self:checkHasFanJi(v) == false and self:checkHasZhuiJi(v) == false then
                                self:markMechaData(hhNum,serverArea,i)
                                table.insert(bRet, v)
                            else
                                do break end
                            end
                        end
                    end
                end
            end
        end
    -- end

    return bRet
end

-- 检测该回合是否还有机甲战斗的数据，如果有，则战斗继续
function battleSceneUtils:checkTurnHasMechaReport(hhNum)
    for area=2,1,-1 do -- 先判断进攻方
        for pos=1,7,1 do
            local data = self:getMechaAttackData(area,pos,hhNum,true)
            if #data > 0 then
                -- print("机甲战斗数据还有，战斗继续")
                return true
            end
        end
    end
    -- print("机甲战斗数据没了，战斗结束")
    return false
end

function battleSceneUtils:formatMechaReportData(str)
    local bRet = {}
    local tmp = Split(str, "-")
    bRet.aPos = tonumber(tmp[1]) -- 攻击者号位（7为机甲）
    bRet.hpLose = tonumber(tmp[2]) -- 失去血量
    bRet.hpCur = tonumber(tmp[3]) -- 当前血量
    bRet.bPos = tonumber(tmp[4]) -- 被攻击者号位（7为机甲）
    -- 机甲储能的数据（）
    if tmp[5] and tmp[5] ~= "" then -- 技能
        bRet.skillKey = {}
        local strTb = Split(tmp[5], "&")
        for k, v in pairs(strTb) do
            if string.find(v, "TA") then -- 刷新自己机甲的当前血量
                bRet.curBlood = tonumber(string.sub(v, 3))
            elseif string.find(v, "|") ~= nil then -- 机甲储能的数据
                bRet.energyInfo=v
            elseif string.find(v, "MT") then --机甲m6技能，攻击杀死目标后触发爆炸
                bRet.skillKey["MT"] = v
            else -- 其他正常的技能数据
                bRet.skillKey[v] = 1
            end
        end
    end
    return bRet
end

-- 机甲协同战舰攻击
function battleSceneUtils:mechaFollowShip(fireShip, hhNum)
    -- print("#test# 机甲协同攻击 :",fireShip.area,fireShip.pos)
    local allData = self:getMechaAttackData(fireShip.area, fireShip.pos)
    local dataStr = allData[1]
    if dataStr then
        -- print("#test# 攻击数据 :",dataStr)
        -- tank的area跟数据是反的。。。
        local fireMecha = self:getAttackMecha(fireShip.area)
        local beAttackedMecha = self:getBeAttackedMecha(fireShip.area)
        local function attackCallBack()
            local data = self:formatMechaReportData(dataStr)
            if data.bPos == self.mechaPos and beAttackedMecha and beAttackedMecha:checkCanBattle() then
                beAttackedMecha:beAttacked(data,0)
            end

            -- 协同攻击触发反弹
            if string.find(dataStr, "FB") ~= nil then
                print("协同攻击触发反弹")
                if fireShip:getLeftNum()>0 then
                    local attDataStr = Split(dataStr, "FB_")[2]
                    local attDataTb = Split(attDataStr, "_")
                    fireShip:beAttacked(0.1, fireShip.tid, attDataTb[1], attDataTb[1].."-"..attDataTb[2], true, nil, nil, nil, nil, fireShip.pos, nil, nil, nil, nil, nil, {})
                end
            end

            -- m5buff回合前掉血，当对面有船的时候再船攻击前检测，对面没船了，在协同攻击后这里检测
            local isAllDie = true
            local tankList = self.bs["allT"..(3-fireShip.area)]
            for k, v in pairs(tankList) do
                -- print(k, v.isSpace, v.willDie, v.num)
                if v.isSpace == false and v.willDie == false then
                    isAllDie = false
                end
            end
            --print("023ufnvaos;jfdsf......:", hhNum, isAllDie, fireShip.area)
            if isAllDie==true then
                self:checkFirePre(fireShip, hhNum)
            end
        end
        local params = {callBack=attackCallBack}
        if fireMecha and fireMecha:checkCanBattle() then
            fireMecha:attack(params)
        elseif beAttackedMecha then
            -- 有战斗数据，但是没有机甲，显示导弹轰炸对方机甲
            beAttackedMecha:beAttackedByDaoDan(params)
        end
    end
end

-- 获取攻击的机甲对象，和被攻击的机甲对象
function battleSceneUtils:getAttackMecha(area)
    return self.mechaTb[area]
end

-- 获取被攻击的机甲对象
function battleSceneUtils:getBeAttackedMecha(attackArea)
    return self.mechaTb[3 - attackArea]
end

-- 获取机甲攻击的目标
function battleSceneUtils:getMechaAttackTarget(area, pos)
    local bRet = nil
    if pos < 7 then
        bRet = self.bs["allT"..(3-area)][pos]
    elseif pos == 7 then
        bRet = self:getBeAttackedMecha(area)
    end
    return bRet
end

-- 回合结束，机甲发起攻击
function battleSceneUtils:mechaAttackHandler(cb)
    -- 后端的area
    local firstArea = self.bs.playerData[1][3] == 1 and 1 or 2
    local secondArea = 3 - firstArea
    local function attackCallBack()
        self:mechaAttack(secondArea, cb)
    end
    self:mechaAttack(firstArea, attackCallBack)
end

-- 本轮机甲攻击结束，判断是否追击
function battleSceneUtils:checkHasZhuiJi(dataStr)
    if string.find(dataStr, self.zjKey) ~= nil then
        return true
    elseif string.find(dataStr, self.zjKey2) ~= nil then -- 储能攻击触发的话也相当于一个连击
        return true
    end
    return false
end

-- 本轮机甲攻击结束，判断对方是否反击
function battleSceneUtils:checkHasFanJi(dataStr)
    if string.find(dataStr, self.fjKey) ~= nil then
        return true
    end
    return false
end

function battleSceneUtils:getExtraKeyFromStr(dataStr, targetKey)
    local dataVo = self:formatMechaReportData(dataStr)
    if dataVo.skillKey then
        local key = nil
        for k,v in pairs(dataVo.skillKey) do
            local headStr = string.sub(k,1,2)
            if (headStr == targetKey) then
                key = k
                do break end
            end
            -- FF也代表反击，只不过是机甲普攻的反击，特殊处理成FF
            if targetKey == self.fjKey and headStr == "FF" then
                key = self.fjKey..string.sub(k,3)
                do break end
            end
        end
        return key
    end
end

-- 反击成功击杀一个目标，会立刻再反击一下，检测此情况
function battleSceneUtils:checkFanJiNextHandler(dataStr,area,cb)
    local nextAllData = self:getMechaAttackData(area,self.mechaPos,nil,true,"MD")
    if nextAllData[1] then -- 触发二次反击技能
        local fanjiKey = self:getExtraKeyFromStr(nextAllData[1], self.fjKey)
        if fanjiKey then
            self:mechaAttack(area, cb, fanjiKey)
            do return end
        end
    end
    cb()
end

-- 反击逻辑
function battleSceneUtils:fanJiHandler(dataStr,area,cb)
    -- print("#test# ".."机甲"..self:getAttackMecha(3-area).mechaId.."判断反击",dataStr)
    -- FF为机甲普通攻击产生的反击标识，反正查不到数据
    if self:checkHasFanJi(dataStr) == true or string.find(dataStr, "FF") ~= nil then
        -- print("#test# ".."机甲"..self:getAttackMecha(3-area).mechaId.."触发反击")
        local function fanjiCallBack()
            -- 继续走流程
            local function goToHandler()
                -- print("#test# ".."机甲"..self:getAttackMecha(3-area).mechaId.."反击结束，判断对方是否继续追击")
                if self:zhuiJiHandler(area,cb) == true then
                    do return end
                else
                    -- print("#test# ".."机甲"..self:getAttackMecha(3 - area).mechaId.."反击结束，对方不追击，下一个流程cb")
                    cb()
                end
            end
            -- print("#test# ".."机甲"..self:getAttackMecha(3-area).mechaId.."反击结束，判断是否触发二次反击")
            -- 反击结束，先判断是否触发s251技能，二次反击
            self:checkFanJiNextHandler(dataStr,3-area,goToHandler)
        end
        local fanjiKey = self:getExtraKeyFromStr(dataStr, self.fjKey)
        if fanjiKey then
            self:mechaAttack(3 - area, fanjiCallBack, fanjiKey)
            return true
        end
    end
    return false
end

-- 追击逻辑
function battleSceneUtils:zhuiJiHandler(area,cb)
    local nextAllData = self:getMechaAttackData(area,self.mechaPos,nil,true,self.zjKey)
    if #nextAllData <= 0 then
        nextAllData = self:getMechaAttackData(area,self.mechaPos,nil,true,self.zjKey2)
    end
    -- print("#test# ".."机甲"..self:getAttackMecha(area).mechaId.."判断追击",nextAllData[1])
    if nextAllData[1] and self:checkHasZhuiJi(nextAllData[1]) == true then
        -- print("#test# ".."机甲"..self:getAttackMecha(area).mechaId.."触发追击")
        local zhuijiKey = self:getExtraKeyFromStr(nextAllData[1], self.zjKey)
        if not(zhuijiKey) then
            zhuijiKey = self:getExtraKeyFromStr(nextAllData[1], self.zjKey2)
        end
        if zhuijiKey then
            self:mechaAttack(area, cb, zhuijiKey)
            return true
        end
    end
    return false
end

function battleSceneUtils:getFanJiDataFromTb(allData)
    for k, v in pairs(allData) do
        if self:checkHasFanJi(v) == true then
            return v
        end
    end
end

-- 机甲
function battleSceneUtils:mechaAttack(area, cb, extraKey)
    -- print("#test# ".."机甲"..self:getAttackMecha(area).mechaId.."收到攻击指令：",area,cb,extraKey)
    local allData = self:getMechaAttackData(area, self.mechaPos, nil, nil, extraKey)
    -- G_dayin(allData)
    local dataLen = #allData
    if dataLen > 0 then
        -- 前端area与后端数据是反的
        local fireMecha = self:getAttackMecha(area)
        local function attackCallBack()
            -- print("#test# ".."机甲"..fireMecha.mechaId.."攻击结束.",extraKey)
            local extraType
            if extraKey then
                extraType = string.sub(extraKey, 1, 2)
            end
            -- 如果此次攻击为反击，则直接走cb
            if extraType == self.fjKey then
                -- print("#test# ".."机甲"..fireMecha.mechaId.."反击结束 ########")
                cb()
                do return end
            end
            
            local function calllBackFun()
                local fanjiStr = allData[dataLen]
                -- MA（s151技能）的追击串，反击key不在最后一条数据上，需要特殊处理
                if string.find(fanjiStr, "MA") ~= nil then
                    fanjiStr = self:getFanJiDataFromTb(allData) or fanjiStr
                end
                if self:fanJiHandler(fanjiStr,area,cb) == true then
                    do return end
                elseif self:zhuiJiHandler(area,cb) == true then
                    do return end
                end
                cb()
            end
            -- 5号机甲攻击触发翠绿
            for k,v in pairs(allData) do
                if string.find(v, "MK") then
                    self:checkMk(allData, area, calllBackFun)
                    return
                end
            end
            
            calllBackFun()
        end
        -- 6号机甲攻击触发复仇
        for k,v in pairs(allData) do
            if string.find(v, "MQ") then
                self:checkMQ(allData, area, attackCallBack)
                return
            end
        end

        local params = {delayTime1=0.15/self.bs.warSpeed,delayTime2=0.4/self.bs.warSpeed,callBack=attackCallBack,mechaAttack=true,allData=allData}
        if fireMecha and fireMecha:checkCanBattle() then
            -- print("#test# ".."机甲"..fireMecha.mechaId.."发起攻击：",area,cb,extraKey)
            fireMecha:attack(params)
        end
    else
        if cb then
            cb()
        end
    end
end

-- 6号机甲攻击触发复仇
function battleSceneUtils:checkMQ(allData, area, cbFun)
    local hhNum = self.bs.hhNum
    print("#test# 触发6号机甲攻击触发复仇",area, hhNum, allData[1])
    G_dayin(allData)

    local allData1 = {allData[1]}
    local allData2 = {}
    for i=2,#allData do
        table.insert(allData2, allData[i])
    end
    -- isShowMQHD 是否触发机甲m6技能，复仇的时候触发护盾，第一下是普通攻击，第二下是复仇攻击，护盾在第二下触发
    local function attFun(attData, attCallFun, isShowMQHD)
        G_dayin(attData)
        local fireMecha = self:getAttackMecha(area)
        local params = {delayTime1=0.15/self.bs.warSpeed,delayTime2=0.4/self.bs.warSpeed,callBack=attCallFun,mechaAttack=true,allData=attData, isShowMQHD=isShowMQHD}
        if fireMecha and fireMecha:checkCanBattle() then
            print("#test# ".."机甲"..fireMecha.mechaId.."发起攻击：",area,cb,extraKey)
            fireMecha:attack(params)
        end
    end
    local function attFun2()
        attFun(allData2, cbFun, true)
    end
    attFun(allData1, attFun2, false)
end

-- 5号机甲攻击触发翠绿
function battleSceneUtils:checkMk(allData, area, cbFun)
    local hhNum = self.bs.hhNum
    -- print("#test# 触发机甲m5翠绿印记",area, hhNum)
    -- G_dayin(allData)
    -- G_dayin(self.mechaYjReport)
    
    if self.mechaYjReport[hhNum] then
        local buffInfo = self.mechaYjReport[hhNum][3 - area]
        G_dayin(buffInfo)
        -- local buffInfo = {}
        -- for k,v in pairs(buffInfo2) do
        --     local ltb=Split(v, "-")
        -- end
        local fireMecha = self:getAttackMecha(area)
        fireMecha:playM5Skill(area, buffInfo, function(posIndex, canGo, attNum, leftHp, boomTb, buffNum, target, hasML)
            -- print("jjjjjjdjjj....")
            -- G_dayin(boomTb)
            if boomTb and #boomTb>0 then
                for k,v in pairs(boomTb) do
                    local beAttInfo = Split(v, "-")
                    local beAttIdx = beAttInfo and beAttInfo[1] and beAttInfo[1]
                    -- print("nnnn....", beAttIdx)
                    -- G_dayin(beAttInfo)
                    if beAttIdx then
                        beAttIdx = tonumber(beAttIdx)
                        if beAttIdx<7 then
                            local tank = self.bs["allT"..(3 - area)][beAttIdx]
                            tank:beAttacked(0.1, tank.tid, beAttInfo[2], beAttInfo[2].."-"..beAttInfo[3], true, nil, nil, nil, nil, tank.pos, nil, nil, nil, nil, nil, {})
                        elseif beAttIdx==7 then
                            local beAttackedMecha = self.mechaTb[3 - area]
                            local data = {hpLose=beAttInfo[2], hpCur=beAttInfo[3]}
                            if beAttackedMecha and beAttackedMecha:checkCanBattle() then
                                beAttackedMecha:beAttacked(data,0.1)
                            end
                        end
                    end
                end
            end
            if canGo==true then
                cbFun()
                return
            end
            print("增加buff。。。", posIndex, target, hasML, buffNum)
            if posIndex<7 then
                target:animationCtrlByType("MK"..buffNum)
            elseif posIndex==7 then
                if target then
                    target:showExtraAttackAction("MK"..buffNum)
                end
            end

            if hasML and posIndex==7 and target then
                target:showExtraAttackAction("ML"..hasML)
            end

            print("号位掉血。。。", posIndex, canGo, attNum, leftHp)
            if attNum and leftHp then
                if posIndex<7 then
                    local tank = self.bs["allT"..(3 - area)][posIndex]
                    -- print("beAttacked", tank.tid, attNum)
                    tank:beAttacked(0, tank.tid, attNum, attNum.."-"..leftHp, true, nil, nil, nil, nil, tank.pos, nil, nil, nil, nil, nil, {})
                elseif posIndex==7 then
                    local beAttackedMecha = self.mechaTb[3 - area]
                    local data = {hpLose=tonumber(attNum), hpCur=tonumber(leftHp)}
                    if beAttackedMecha and beAttackedMecha:checkCanBattle() then
                        beAttackedMecha:beAttacked(data,0)
                    end
                end
            end
        end)
    else
        cbFun()
    end
end

-- 5号机甲检查开战前是否掉血
function battleSceneUtils:checkFirePre(tank, hhNum)
    local serverArea = 3-tank.area
    -- print("5号机甲检查开战前是否掉血", hhNum, tank.pos, tank.area)
    -- G_dayin(self.mechaBefinfo[hhNum])
    if self.mechaBefinfo and self.mechaBefinfo[hhNum] and self.mechaBefinfo[hhNum][serverArea] then
        local ftb = self.mechaBefinfo[hhNum][serverArea]
        -- G_dayin(ftb)
        for k,v in pairs(ftb) do
            local ltb=Split(v, "-") or {}
            -- print("cccc.....", tonumber(ltb[1]), tank.pos)
            if tonumber(ltb[1])==tank.pos then
                tank:animationCtrlByType("MJ")
                tank:beAttacked(0, tank.tid, ltb[2], ltb[2].."-"..ltb[3], true, nil, nil, nil, nil, tank.pos, nil, nil, nil, nil, nil, {})
            end
        end
    end
end

function battleSceneUtils:checkMechaAlive(area)
    local mecha = self:getAttackMecha(area)
    if mecha and mecha:checkCanBattle() == true then
        return true
    else
        return false
    end
end

function battleSceneUtils:getCurTurnMechaReportLen(hhNum)
    local bRet = 2.5
    if self.mechaReport and self.mechaReport[hhNum] then
        local num = 0
        for k,v in pairs(self.mechaReport[hhNum]) do
            num = num + #v
        end
        bRet = bRet + num * 2.2
    end
    -- print("getCurTurnMechaReportLen === ",bRet,hhNum)
    return bRet
end

function battleSceneUtils:mhSkillHandler(callBack,hhNum)
    if self.mechaMhReport and self.mechaMhReport[hhNum] and self.mechaMhReport[hhNum][1] and self.mechaMhReport[hhNum][2] and (SizeOfTable(self.mechaMhReport[hhNum][1])>0 or SizeOfTable(self.mechaMhReport[hhNum][2])>0) then
        local data = self.mechaMhReport[hhNum]
        local totalNum = 0
        for area, v in pairs(data) do
            totalNum = totalNum + #v
        end
        if totalNum < 1 then -- 双方都没有数据要播，直接走下一步
            if callBack then
                callBack()
            end
            do return end
        end
        local num = 0
        for area, v in pairs(data) do
            for kk, vv in pairs(v) do
                num = num + 1
                local strTb = Split(vv, "-")
                local dmg = tonumber(strTb[1]) or 0
                local leftNum = tonumber(strTb[2]) or 0
                local pos = tonumber(strTb[3])
                if pos ~= nil and (pos >= 1 and pos <= 6) and dmg > 0 then
                    local targetFleet = self:getMechaAttackTarget(area, pos)
                    if targetFleet then
                        if targetFleet:checkIsFiredByMecha() == true then
                            local btdata = dmg.."-"..leftNum.."-0-0MH"
                            local paramTb = {isMecha=true}
                            local attackerData, beAttackerData = self.bs:checkAnimEffectByData(btdata)
                            -- print("#test# "..targetFleet.area.."方"..pos.."号船".."受到MH燃烧伤害 ",btdata)
                            if num >= totalNum then
                                paramTb.effectEndCallback = callBack
                            end
                            targetFleet:beAttacked(0, 1, 23, btdata, true, beAttackerData, nil, nil, nil, self.mechaPos, nil, nil, nil, nil, nil, paramTb)
                        else
                            if num >= totalNum then -- 最后一条数据，必触发回调，防止数据异常，导致战斗停止
                                if callBack then
                                    callBack()
                                end
                                do return end
                            end
                        end
                    else
                        if num >= totalNum then -- 最后一条数据，必触发回调，防止数据异常，导致战斗停止
                            if callBack then
                                callBack()
                            end
                            do return end
                        end
                    end
                else
                    if num >= totalNum then -- 最后一条数据，必触发回调，防止数据异常，导致战斗停止
                        if callBack then
                            callBack()
                        end
                        do return end
                    end
                end
            end
        end
        if num < 1 then -- 双方数据都没有播放成功，直接走下一步
            if callBack then
                callBack()
            end
            do return end
        end
    else
        -- 没有燃烧数据，直接走下一步
        if callBack then
            callBack()
        end
    end
end
---------------------------- 灭世机甲 ----------------------------
