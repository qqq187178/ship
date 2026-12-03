
poseidonEquipDialog=commonDialog:new()

function poseidonEquipDialog:new(layerNum,ePos)
    local nc={}
    nc.needRefresh = false
    setmetatable(nc,self)
    self.__index=self
    self.ePos = ePos or 1 --1王冠 2三叉戟 3臂甲 4甲裙 5腿甲
    self.eIndex = 1       --选中的 技能ID
    self.eNodeArr = {}
    self.upBtnArr = {}
    self.showType = 1      --1当前等级状态 2最大等级预览
    self.layerNum=layerNum
    self.showMax = false
    G_ap("public/poseidon/poseidonEffect3")
    return nc
end

function poseidonEquipDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    self.bkg = G_addSp_noPlist(self.bgLayer, "public/poseidon/pdn_main_bg1.jpg", ccp(G_SW / 2,G_SH-79), {anchorCcp=ccp(0.5,1)})

    local eff = G_addOneEff(self.bkg,ccp(G_SW / 2,G_SH - 349 + 79 + 35),30,"pdn_equip_bg_eff",{delay = 0.2,scale = 2,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})

    self.eicon = G_addSp(self.bkg,ccp(G_SW / 2,G_getH(self.bkg) - 206),"pdn_wg_icon.png",{anchorCcp=ccp(0.5,1)})

    --抽奖记录
    local function shareFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self.showType = self.showType == 1 and 2 or 1
        local able = self.showType == 2 and true or false
        self:showMaxEquip(able)
        self.showMax = able
        self:initCoreSkill()
    end
    local shareBtn = G_addBtn(self.bgLayer,self.layerNum, ccp(15, G_SH- 144),"","pdn_equip_preview.png","pdn_equip_preview.png",shareFunc,{anchorCcp=ccp(0,1),childNum = 2})
    
    self:initUpgradeBtn()
    self:initSkillList()
    self:initCoreSkill()
    self:initProNode()
    self:changeEIconSp()
    -- self:showCoreSkillUnLockAni()

    if poseidonVoApi:isFirst() and not otherGuideMgr:checkGuide(226) then
        if self.qhBtn then
            otherGuideMgr:setGuideStepField(226,self.qhBtn,true)
            otherGuideMgr:showGuide(226)
        end
    end

     --道具列表
    local propNode = poseidonVoApi:showPropListNode(self.layerNum + 1,self) 
    self.bgLayer:addChild(propNode,8)
     propNode:setPosition(ccp(G_SW / 2 - G_getCx(propNode),G_SH - 111))
    self.propNode = propNode
    G_addSp(self.bgLayer,ccp(G_SW / 2,G_SH -111),"pdn_prop_bg.png",{anchorCcp = ccp(0.5,0)})
end

function poseidonEquipDialog:changeEIconSp()
    local img,posY= poseidonVoApi:getEiconFrame(self.ePos)
    G_changeSprite(self.eicon,img)
    self.eicon:setAnchorPoint(ccp(0.5,1))
    self.eicon:setPosition(ccp(G_SW / 2,G_getH(self.bkg) - posY))
end

function poseidonEquipDialog:initUpgradeBtn()
    if self.upBtnNode and G_isNull(self.upBtnNode) == false then
        self.upBtnNode:removeAllChildrenWithCleanup(true)
        self.upBtnNode = nil
    end
    self.upBtnNode = G_addNode(self.bgLayer,ccp(0,0),{size = CCSizeMake(G_SW,G_SH), anchorCcp = ccp(0,0)})

    self.upBtnArr = {}
    local drawFunc = function(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local state,cfg = poseidonVoApi:getpdnEquipState(self.ePos)

        if state == 3 then
            return
        end

        if state == 2 then
            local able  = poseidonVoApi:checkIsTP(cfg)
            if not able then
                G_showTipsDialog(getlocal("poseidon_equip_tp_tips",{getlocal("poseidon_equip_name" ..cfg.pre),cfg.preLv}))
                return 
            end
        end
        local callback = function(data)
            if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==226)then
                otherGuideMgr:toNextStep(227)
            end
            if self.upBtnArr and self.upBtnArr[tag] then
                local rKey = self.upBtnArr[tag].rKey
                local rNum = self.upBtnArr[tag].rNum
                local rType = self.upBtnArr[tag].rType
                if rKey and rNum then
                    playerVoApi:useResNum(rKey, rNum)
                end
            end
            self:showMaxEquip(false)
            self:initUpgradeBtn()
            self:updateProNode(true)
            if state ~= 2 then
                self:showExpAni(data)
                self:showUpEffect()
            end

            if state == 1 and self.ePos == 1 then   --位置1 特殊处理
                self:initCoreSkill()
            end

            if state == 2 then
                self:showTPEffect()
                self:changeEIconSp()
                local isUnLock,lv = poseidonVoApi:getCoreSkillUnLock(self.ePos)
                if isUnLock and lv == 1 and self.ePos ~= 1 then       --只有第一次突破播放解锁主动节能动画 王冠的核心技能是默认解锁的
                    self:showCoreSkillUnLockAni()
                else
                    self:initCoreSkill()
                end
            end
        end
        if tag == 2 then        --一键强化
            local num = poseidonVoApi:getOneKeyUpCostItem(self.ePos)
            poseidonVoApi:poseidon_upgrade(num,self.ePos,callback)
        else
            if state == 2 then  --突破
                poseidonVoApi:poseidon_advance(self.ePos,callback)
            else
                poseidonVoApi:poseidon_upgrade(1,self.ePos,callback)
            end
        end
    end
    local state = poseidonVoApi:getpdnEquipState(self.ePos)

    if state == 3 then
        G_addLb(self.upBtnNode,ccp(G_SW / 2,183),getlocal("alliance_lvmax"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
        return
    end

    local costList = poseidonVoApi:getUpCostItem(self.ePos)
    local strArr = {
        {getlocal("super_weapon_rebuild"),getlocal("breakthrough"),getlocal("alliance_lvmax")},
        {getlocal("super_weapon_rebuildAuto"),getlocal("super_weapon_rebuildAuto"),getlocal("super_weapon_rebuildAuto")},
    }
    local len = state == 2 and 1 or 2
    local oneNum = poseidonVoApi:getOneKeyUpCostItem(self.ePos)
    for i = 1, len do
        local isOne = i == 1
        local x = isOne and G_SW / 2 - 54.5 - 78 or G_SW / 2 + 54.5 + 78
        local bstr = isOne and "newUI_btn5.png" or "newUI_btn4.png"
        local oy = G_isIPad(23,183)
        local oneBtn,btnMenu = G_addBtn(self.upBtnNode, self.layerNum, ccp(x,oy),strArr[i][state], bstr, bstr, drawFunc, { tag = i,anchorCcp=ccp(0.5,0)})
        local se_node_gem = G_addNode(oneBtn, ccp(0, G_getH(oneBtn) + 18), {
            anchorCcp = ccp(0.5, 0.5),
        })
        if i == 1 and poseidonVoApi:isFirst() then
            self.qhBtn = oneBtn
        end
        local mW = 0
        local able = true
        for k, v in pairs(costList) do
            local sp_sel = G_addItem(se_node_gem,self.layerNum, ccp(mW, 0),50,v,{
                anchorCcp = ccp(0, 0.5),
                isNoBg = true,
            })
            -- local sp_sel = G_addSp(se_node_gem, ccp(mW, 0), v.pic, {
            --     layerNum = self.layerNum,
            --     anchorCcp = ccp(0, 0.5),
            --     scale = 0.5,
            -- })
            local cnum =v.num
            if i == 2 and oneNum > 0 then
                cnum = v.num * oneNum
            end

             local pnum = playerVoApi:getResByrkey(v.key)
            if v.type == "pdn" then
                pnum = poseidonVoApi:getPropNum(v.key)
            end
            --.. "/" .. FormatNumber(pnum)
            local lb_gem = G_addLb(se_node_gem, ccp(G_getPx(sp_sel) + G_getW(sp_sel, true), 0), FormatNumber(cnum) , G_getLS(20, 20), {
                fColor = ccc3(168, 168, 168),
                anchorCcp = ccp(0, 0.5)
            })
            local ox = k == 1 and 10 or 0
            mW = mW + G_getW(sp_sel, true) + G_getW(lb_gem) + ox
           
            if pnum < v.num then
                able = false
                lb_gem:setColor(G_ColorRed)
            end
            se_node_gem:setContentSize(CCSizeMake(mW, 1))
            local sw = G_getW(oneBtn) * 0.5
            se_node_gem:setPositionX(G_getW(oneBtn) * 0.5)
            se_node_gem:setAnchorPoint(ccp(0.5, 0.5))
            oneBtn:setEnabled(able)
            self.upBtnArr[i] = {rType = v.type,rKey = v.key,rNum = cnum,btnMenu = btnMenu,upBtn = oneBtn,se_node_gem= se_node_gem,lb = lb_gem}
        end
        -- G_addLayerColor(se_node_gem,ccp(0,0),{size = se_node_gem:getContentSize(),color = ccc3(255,0,0)})
    end
    if state == 2 then
        if self.upBtnArr[1] then
            self.upBtnArr[1].btnMenu:setPositionX(G_SW  / 2)
        end
    end
end

function poseidonEquipDialog:showExpAni1(data)
    local num = data.num
    local addexps = data.addexps
    for i =1,num do
        local exp = 1
        if SizeOfTable(addexps) > 0 then
            local akey = G_table_valueByKey(addexps[1],i)
            if akey then
                exp = addexps[2][akey]
            end
        end
        local ft = exp > 1 and G_LhljBattleDmgFontSrc or G_LhljBattleBlockFontSrc
        --358
        local recoverHpLb = G_addBMLb(self.bgLayer, ccp(G_SW/ 2, 297), string.format("+%d", exp), ft, 24, {anchorCcp = Anchor.MiddleCenter, zorder = 30})
        recoverHpLb:runAction(CCSequence:createWithTwoActions(CCMoveBy:create(0.5, ccp(0, 50)), CCCallFunc:create(function (...)
            recoverHpLb:removeFromParentAndCleanup(true)
            recoverHpLb = nil
        end)))
    end

    local BATCH_SIZE = 5 -- 每批处理数量
    local interval = 0.4 -- 批次间隔
    local remain = data.num
    
    local function createBatch()
        local count = math.min(BATCH_SIZE, remain)
        for i=1,count do
            -- ...原有单个动画创建逻辑...
            -- 修改单次动画时长为 2/data.num 秒
            recoverHpLb:runAction(CCSequence:createWithTwoActions(
                CCMoveBy:create(2/data.num, ccp(0, 50)), 
                CCCallFunc:create(removeFunc)
            ))
        end
        remain = remain - count
        if remain > 0 then
            self:runAction(CCSequence:createWithTwoActions(
                CCDelayTime:create(interval), 
                CCCallFunc:create(createBatch)
            ))
        end
    end
    createBatch()
end

function poseidonEquipDialog:showExpAni(data)
    local MAX_DURATION = 2  -- 总时长限制2秒
    local BATCH_SIZE = math.ceil(data.num/(MAX_DURATION/0.4)) -- 动态计算批次数量
    local BATCH_INTERVAL = math.min(0.1, MAX_DURATION/data.num) * 2 -- 动态间隔

-- 重新计算单个动画时长（总时长包含批次间隔）
    local totalBatches = math.ceil(data.num/BATCH_SIZE)
    local actualMaxDuration = MAX_DURATION - (totalBatches-1)*BATCH_INTERVAL
    local perAnimTime = math.max(0.1, actualMaxDuration/totalBatches) -- 最低0.1秒

    local addexps = data.addexps
    -- 计算单个动画持续时间（根据总数量动态调整）
    local remain = data.num
    local batchIndex = 1  -- 当前批次序号
    
    -- 创建单个动画的方法
    local function createAnim(index)
        local exp = 1
        if SizeOfTable(addexps) > 0 then
            local akey = G_table_valueByKey(addexps[1],index)
            if akey then
                exp = addexps[2][akey]
            end
        end
        
        local ft = exp > 1 and G_LhljBattleDmgFontSrc or G_LhljBattleBlockFontSrc
        local recoverHpLb = G_addBMLb(self.bgLayer, ccp(G_SW/2, 297), 
            string.format("+%d", exp), ft, 24, {
                anchorCcp = Anchor.MiddleCenter, 
                zorder = 30 + math.ceil(index/BATCH_SIZE)  -- 按实际索引计算层级
            })
        
        -- 添加随机水平偏移（0~30像素）防止完全重叠
        local randX = math.random(-30, 50)  -- 改为双向随机
        recoverHpLb:setPositionX(G_SW/2 + randX)
        
        -- 运行动画（缩短移动距离到30像素）
        local moveAction = CCEaseSineOut:create(CCMoveBy:create(perAnimTime, ccp(0, 50)))
        local fadeAction = G_getActionSequence({
            CCDelayTime:create(perAnimTime * 0.2),
            CCEaseExponentialOut:create(CCFadeOut:create(perAnimTime * 0.8))
        })
        
        recoverHpLb:runAction(G_getActionSequence({
            G_getActionSpawn({moveAction, fadeAction}),
            CCCallFunc:create(function()
                recoverHpLb:removeFromParentAndCleanup(true)
            end)
        }))
    end

    -- 批次处理方法
    local function processBatch()
        if tolua.isnull(self.bgLayer) then  -- 添加安全校验
            return
        end
        local count = math.min(BATCH_SIZE, remain)
       -- 添加并行创建逻辑
        self.bgLayer:stopAllActions()
        for i = 1, count do
            local currentIndex = (batchIndex-1)*BATCH_SIZE + i
            createAnim(currentIndex)
        end
        remain = remain - count
        batchIndex = batchIndex + 1
        if remain > 0 then
            self.bgLayer:runAction(G_getActionSequence({
                CCDelayTime:create(BATCH_INTERVAL),
                CCCallFunc:create(processBatch)
            }))
        end
    end
    
    processBatch()  -- 开始执行
end

function poseidonEquipDialog:initSkillList()
    local mH = G_getH(self.bkg)
    local posArr = {
        ccp(27,mH - 57),ccp(421,mH - 72),ccp(27,mH - 353),ccp(421,mH - 363)
    }

    local skillFunc = function(t1,t2,tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag ~= self.eIndex then
            self.eIndex = tag
        else
            return 
        end
        self:refreshSelEquip()
    end

    local skillAssociation = poseidonVoApi:getPoseidonCfgByKey("skillAs")[self.ePos]
    for k, v in pairs(skillAssociation.ps) do
        local snode = G_addNode(self.bkg,posArr[k], {childNum = 1,anchorCcp = ccp(0,1),size = CCSizeMake(197,168)})
        local sicon = G_addSp(snode,ccp(95.5,117.5),poseidonVoApi:getSkillIcon(v),{tag = k,layerNum = self.layerNum,callFun = skillFunc,anchorCcp=ccp(0.5,0.5)})
        local sicon_sel = G_addSp(snode,ccp(95.5,117.5),"pdn_skill_sel.png",{anchorCcp=ccp(0.5,0.5)})
        -- local snbg = G_addSp(snode,ccp(95,68),"pdn_skill_name_bg.png",{anchorCcp=ccp(0.5,0.5)})
        -- local sname = G_addLb(snbg,getCenterPoint(snbg),poseidonVoApi:getSkillName(v),G_getLS(18,16),{anchorCcp=ccp(0.5,0.5)})
        -- local sdbg = G_addSp(snode,ccp(98,46),"pdn_skill_desc_bg.png",{anchorCcp=ccp(0.5,0.5)})
        local size = CCSizeMake(197,52)
        local sdbg=G_addScale9Sp(snode, ccp(98,69), "pdn_skill_desc_bg.png", CCRect(98,26,1,1), size, {anchorCcp=ccp(0.5,1)} )

        local desc = poseidonVoApi:getSkillDesc(v,self.ePos)
        sicon_sel:setVisible(false)
        local sdes = G_addWrapLb(sdbg, getCenterPoint(sdbg),desc, G_getLS(16,14),G_getW(sdbg) - 2, {anchorCcp=ccp(0.5,0.5), lbType="center"})
        sdbg:setContentSize(CCSizeMake(197,G_getH(sdes) + 10))
        sdes:setPosition(getCenterPoint(sdbg))
        self.eNodeArr[k] = {sdbg = sdbg,skillId = v,icon = sicon,sel = sicon_sel,des = sdes}
    end
    -- self:refreshSelEquip()
end

function poseidonEquipDialog:refreshSelEquip()
    for k, v in pairs(self.eNodeArr) do
        v.sel:setVisible(self.eIndex == k)
    end
end


function poseidonEquipDialog:showMaxEquip(able)
    for k, v in pairs(self.eNodeArr) do
        local desc = poseidonVoApi:getSkillDesc(v.skillId,self.ePos,able)
        v.des:setString(desc)
        v.sdbg:setContentSize(CCSizeMake(197,G_getH(v.des) + 10))
        v.des:setPosition(getCenterPoint(v.sdbg))
    end
    if self.upBtnNode then
        self.upBtnNode:setVisible(not able)
    end
    self:setCoreSkillShow(able)
    local state,cfg = poseidonVoApi:getpdnEquipState(self.ePos)
   
    if self.proNode then
        self.proNode:setVisible(not able)
    end
     local isTp = false
    if state == 2 then
        isTp  = poseidonVoApi:checkIsTP(cfg)
    end

    if self.proNode and isTp  or state == 3 then
        self.proNode:setVisible(false)
    end
end

function poseidonEquipDialog:initCoreSkill()
     if self.csbg and G_isNull(self.csbg) == false then
        self.csbg:removeAllChildrenWithCleanup(true)
        self.csbg = nil
    end
    local isUnLock,lv = poseidonVoApi:getCoreSkillUnLock(self.ePos)

    local mH = G_getH(self.bkg)
    local csbg = G_addSp(self.bkg,ccp(G_SW / 2,mH - 555),"pdn_zd_skill_bg.png",{anchorCcp=ccp(0.5,1)})
    self.csbg = csbg
    local fSize = G_getLS(22,20)
    local skillAssociation = poseidonVoApi:getPoseidonCfgByKey("skillAs")[self.ePos]

    local skillId = skillAssociation.cs
    local skillList = poseidonVoApi:getCfg("skillList")
    lv = self.showMax and SizeOfTable(skillList[skillId]) or lv
    local skCfg = poseidonVoApi:getSkillCfg(skillId,lv,self.showMax)
    local simg = poseidonVoApi:getSkillIcon(skillId)
    local sicon = G_addSp(csbg,ccp(85.5,89.5),simg,{anchorCcp=ccp(0.5,0.5)})
    self.needRefresh = false
    local tipsLb = G_addWrapLb(self.csbg, ccp(G_SW - 15,G_getCy(csbg)),"", G_getLS(20,16),200, {anchorCcp=ccp(1,0.5), lbType="right"})
    tipsLb:setVisible(false)
    
    if not self.showMax then
        local tlb = getlocal("poseidon_core_skill_unlock",{lv})
        if self.ePos == 1 then
            local slv = poseidonVoApi:getpdnSkillLevel(self.ePos)
            if slv > 0 then
                isUnLock = true 
            else
                tlb = getlocal("poseidon_core_skill_unlock2")
            end
        end
        if not isUnLock then
            self.coreSkillMask = G_addSp(sicon,getCenterPoint(sicon),"pdn_equip_mask.png",{anchorCcp=ccp(0.5,0.5)})
            tipsLb:setVisible(true)
            tipsLb:setString(tlb)
        else
            self.coreSkillMask = nil
            local timeData = poseidonVoApi:getCoreSkillTime(self.ePos)
            if timeData then
                self.needRefresh = true
                tipsLb:setVisible(true)
                tipsLb:setString(getlocal("backstage29105"))
                local proSpr,proSpr2 = AddProgramTimer(sicon,ccp(G_getW(sicon) / 2,G_getH(sicon)/2),101,102,nil,simg,"pdn_equip_mask.png",103,nil,nil,nil,nil,1)
                local sp_pro = tolua.cast(sicon:getChildByTag(101),"CCProgressTimer")
                local proBg = tolua.cast(sicon:getChildByTag(103),"CCProgressTimer")
                self.sp_pro = sp_pro
                self.timeData = timeData
                proSpr:setRotation(-90)
                -- proBg:setRotation(-90)
    
                local pro = (timeData[1] - base.serverTime) / skCfg.cd * 100
                pro = pro > 100 and 100 or pro
                sp_pro:setPercentage(pro)
            end
        end
    end
    local ox,oy = 184,20
    if G_isIOS()==false then
        ox = 180
        oy = 15
    end
    local slv = G_addLb(csbg,ccp(G_getPx(sicon),17),"LV." .. lv,18,{anchorCcp=ccp(0.5,0.5),fColor = ccc3(255,227,122)})
    local skillName = poseidonVoApi:getSkillName(skillId)
    local sname = G_addLb(csbg,ccp(ox,G_getH(csbg) - oy),skillName,fSize,{anchorCcp=ccp(0,1),fColor = ccc3(183,247,255)})
    local desc = poseidonVoApi:getSkillDesc(skillId,self.ePos,nil,lv,self.showMax)
    local sdes = G_addWrapLb(csbg,ccp(G_getPx(sname),G_getPy(sname) - G_getH(sname) - 8),desc, G_getLS(18,16),270, {anchorCcp=ccp(0,1), lbType="left"})
    
    if skillAssociation.u and skillAssociation.u == 1 then
        local sdtime,tdes
        local cdtime = math.floor(skCfg.cd / 3600)
        -- if skCfg.effectTime then    --有持续时间的-90
            sdtime = math.floor(skCfg.et / 3600)
            tdes = getlocal("poseidon_skill_time2",{sdtime,cdtime})
        -- else
        --     tdes = getlocal("poseidon_skill_time1",{cdtime})
        -- end
        if self.needRefresh then
           local time = self.timeData[1] - base.serverTime
            tdes = getlocal("poseidon_skill_cd_time", {GetTimeStrForFleetSlot(time)})
        end
        local stime = G_addWrapLb(csbg,ccp(G_getPx(sdes),G_getPy(sdes) - G_getH(sdes) - 8),tdes,G_getLS(18,16),270, {fColor = ccc3(174,174,174),anchorCcp=ccp(0,1), lbType="left"})
        self.lb_time = stime
    end
    local snbg = G_addSp(csbg,ccp(G_SW,G_getH(csbg) - 7),"pdn_zd_skill_tbg.png",{anchorCcp=ccp(1,1)})
    local sdtr = skillAssociation.u == 1 and getlocal("plane_skill_active") or getlocal("plane_skill_passive") 
    local sdes = G_addWrapLb(snbg, ccp(G_getW(snbg) - 12,G_getH(snbg) / 2),sdtr, G_getLS(18,16),400, {anchorCcp=ccp(1,0.5), lbType="right"})

    --使用主动技能
    local function chooseReward()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local onConfirm = function()
            local callback = function()
                  if skCfg and skCfg.p then        --如果需要道具
                        local item = FormatItem(skCfg.p)[1]
                        playerVoApi:setGems(playerVoApi:getGems()-item.num)
                  end
                self:initCoreSkill()
            end
            poseidonVoApi:poseidon_useskill(self.ePos,callback)
        end
       
       --sType=13 必须有军团才能使用
    --    skCfg.sType = 13
        if skCfg and skCfg.sType == 13 then
            if(allianceVoApi:getSelfAlliance()==nil)then
                G_showTipsDialog(getlocal("poseidon_skill_jt_tips"))
                return
            end

            local jtBuff = poseidonVoApi:checkAlliancebuff()
            -- jtBuff = {b = {0.05,"dmg"},t = 2129566984}
            if jtBuff then  --我方联盟成员攻击+x%,消耗y钻石,buff不可共存
                local str = getlocal("property_".. jtBuff.b[2])
                local tstr = getlocal("poseidon_skill_jt_buff_tips",{str,jtBuff.b[1] * 100})
                -- G_showTipsDialog()
                -- local tipStr = getlocal("poseidon_getDialog_cost_tips", {item.num, skillName, et})
                -- local ptb = {
                --     tipStr = tstr,
                --     closeCallBack = function()
                        
                --     end
                -- }
                -- warAirShipVoApi:showUseDialog(self.layerNum, nil, onConfirm,1,ptb)--cancel
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,getlocal("dialog_title_prompt"),tstr,nil,self.layerNum+1,nil,nil,onConfirm,getlocal("cancel"),getlocal("confirm"))
                return
            end
        end
        -- skCfg.p={u={{gems=1000,index=1}}}
        if skCfg and skCfg.p then        --如果需要道具
            local item = FormatItem(skCfg.p)[1]
            local et = math.floor(skCfg.et / 3600)
            local onum = playerVoApi:getGems()
            if onum < item.num then
                local function gotoChargeFun()
                    G_goToDialog("gb",self.layerNum,true)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("hcgc_main_title_tips_gotoCharge") , nil, self.layerNum + 1)
                return 
            end
            local tipStr = getlocal("poseidon_getDialog_cost_tips", {item.num, skillName, et})
            local ptb = {
                tipStr = tipStr,
                callBack = function()
                end,
                closeCallBack = function()
                    
                end
            }
            warAirShipVoApi:showUseDialog(self.layerNum, item, onConfirm,1,ptb)
        else
            onConfirm() 
        end
    end
    self.coreSkillBtn = G_addBtn(csbg,self.layerNum,ccp(G_SW - 28,63), getlocal("ac_etjtb_open_tzd_pop_btn"),"newUI_btn4.png","newUI_btn4.png",chooseReward,{touchNum = 5,anchorCcp = ccp(1,0)})

    self:setCoreSkillShow(false)
end

function poseidonEquipDialog:setCoreSkillShow(able)
    self.coreSkillBtn:setVisible(not able)
    local isUnLock,lv = poseidonVoApi:getCoreSkillUnLock(self.ePos)
    local timeData = poseidonVoApi:getCoreSkillTime(self.ePos)
    local skillAssociation = poseidonVoApi:getPoseidonCfgByKey("skillAs")[self.ePos]
    if skillAssociation.u == 0 or timeData then
        self.coreSkillBtn:setVisible(false)
    end

    if self.ePos == 1 then
        local slv = poseidonVoApi:getpdnSkillLevel(self.ePos)
        if slv > 0 then
            isUnLock = true 
        end
    end

    if not isUnLock then
        self.coreSkillBtn:setVisible(false)
    end

    if self.showMax then
        self.coreSkillBtn:setVisible(false)
    end

end

function poseidonEquipDialog:initProNode()
    if self.proNode and G_isNull(self.proNode) == false then
        self.proNode:removeAllChildrenWithCleanup(true)
        self.proNode= nil
    end
    local oy = G_isIPad(137,297)
    self.proNode = G_addNode(self.bgLayer,ccp(G_SW/ 2,oy),{size = CCSizeMake(G_SW,16), anchorCcp = ccp(0.5,0.5)})
    local x ,y = G_SW / 2 + 38,G_getH(self.proNode) / 2
    AddProgramTimer(self.proNode,ccp(x,y),11,22,"","pdn_equip_proBg.png","pdn_equip_pro.png",33,1)
    local progress = tolua.cast(self.proNode:getChildByTag(11),"CCProgressTimer")
    -- progress:setPercentage(0)
    local lb_pro = G_addLb(self.proNode, ccp(G_getCx(self.proNode), G_getCy(self.proNode)),"100/200", 20, {childNum = 2,anchorCcp=ccp(0.5,0.5), tag=666})
    local pro_lv = G_addLb(self.proNode, ccp(40, y),"LV.1", 20, {childNum = 2,anchorCcp=ccp(0.5,0.5)})

    self.pro_lb = lb_pro
    self.pro_lv = pro_lv
    self.progress = progress
    self:updateProNode()
end

function poseidonEquipDialog:updateProNode(able)
    local data = poseidonVoApi:getpdnEquipDataByPos(self.ePos)
    local state,cfg = poseidonVoApi:getpdnEquipState(self.ePos)
    self.proNode:setVisible(state == 1)
    local lv,exp,maxExp = poseidonVoApi:getpdnExpByPos(self.ePos)
    -- local maxExp = cfg.exp
    -- if data then
    --     -- exp= data[1]
    --     lv = data[2]
    -- end
    local perNum = exp / maxExp * 100
    self.pro_lb:setString(exp.."/"..maxExp)
    self.pro_lv:setString("LV.".. lv)
    if able then
        local proTo = CCProgressFromTo:create(0.5,self.progress:getPercentage(), perNum)
        self.progress:runAction(G_getActionSequence({proTo}))
    else
        self.progress:setPercentage(perNum)
    end
end

function poseidonEquipDialog:showCoreSkillUnLockAni()
    if self.unLockEffectLayer then
        self.unLockEffectLayer:removeAllChildrenWithCleanup(true)
        self.unLockEffectLayer = nil
    end
    G_ap("public/poseidon/poseidonEffect1")
    G_ap("public/poseidon/poseidonEffect2")
    self.unLockEffectLayer = CCLayer:create()
    self.bgLayer:addChild(self.unLockEffectLayer,10)
    --缩放
    --0-0.3秒 从1-0.4 
    --从0.3-0.7秒 从0.4-0.5 
    --从0.7-0.9秒 从0.5-0.4 
    --从0.9-1.1秒 从0.4-0.25
    --从1.1-1.3秒 从0.25-0.3
    --从1.3-1.5秒 从0.3-0.15
    --从1.5-1.6秒 从0.15-0.25
    --从1.6-1.7秒 从0.25-0.15
    --从1.7-1.8秒 从0.15-0.25
    --从1.8-1.9秒 从0.25-0.15
    --从1.9-2秒 从0.15-0.2

    --旋转
    --0-0.3秒 从0到0 
    --从0.3-0.7秒 从0到15 
    --从0.7-0.9秒 从15到(-15) 
    --从0.9-1秒 从(-15)到10
    --从1-1.1秒 从10到(-10)
    --从1.1-1.2秒 从(-10)到10
    --从1.2-1.3秒 从10到10
    --从1.3-1.5秒 从10到(-10)
    --从1.5-1.6秒 从(-10)到10
    --从1.6-1.7秒 从10到(-10)
    --从1.7-1.8秒 从(-10)到10
    --从1.8-1.9秒 从10到(-10)
    --从1.9-2秒 从(-10)到0
    
    local blackMask = G_addBlackLayer(self.unLockEffectLayer, 0)
    local ofsetY = G_SH - 568 --G_iphoneType_X and  or G_SH /  2
    --GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA   GL_SRC_ALPHA,GL_ONE
    local jjgl = G_addOneEff(self.unLockEffectLayer,ccp(G_SW / 2,ofsetY),20,"pdn_unlock_skill_jjg_",{isOne = true,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
    
    G_DelayTime(self.unLockEffectLayer,function()
        --UI边框动画
        --0-0.1秒 缩放 0.25-0.65
        --0.1-0.4秒 缩放 0.65-0.8
        --0.4-0.6秒 缩放 0.8-0.4

        --0-0.6秒 透明度 1-1
        --0。6-1秒 透明度 1-0
        local skillAssociation = poseidonVoApi:getPoseidonCfgByKey("skillAs")[self.ePos]
        local skillId = skillAssociation.cs
        local uibk = G_addSp(self.unLockEffectLayer,ccp(G_SW / 2,ofsetY),"pdn_skill_fl.png",{
            anchorCcp=ccp(0.5,0.5),
            scale = 0.25,  -- 初始缩放比例
            -- childNum = 30,
        })
        local simg = poseidonVoApi:getSkillIcon(skillId)
        local sicon = G_addSp(uibk,getCenterPoint(uibk),simg,{scale = 3,anchorCcp=ccp(0.5,0.5)})
        
        uibk:runAction(G_getActionSequence({
            -- 缩放动画
            G_getActionSpawn({
                CCScaleTo:create(0.1, 0.65),
                -- CCEaseInOut:create(CCScaleTo:create(0.1, 0.65), 2), -- 0-0.1s
                CCFadeTo:create(0.1, 255)  -- 保持完全可见
            }),
            CCScaleTo:create(0.3, 0.8),
            -- CCEaseInOut:create(CCScaleTo:create(0.3, 0.8), 2),  -- 0.1-0.4s
            CCScaleTo:create(0.2,0.4),
            -- CCEaseInOut:create(CCScaleTo:create(0.2,0.4), 2),  -- 0.4-0.6s
            CCDelayTime:create(0.7),
            -- CCEaseInOut:create(CCMoveTo:create(0.7,ccp(85,G_SH - 715)),3),  -- 0.1-0.4s
            CCMoveTo:create(0.7,ccp(85,G_SH - 715)),
            CCCallFunc:create(function()  -- 必须移除节点
                uibk:removeFromParentAndCleanup(true)
                if self.unLockEffectLayer then
                    G_rp("public/poseidon/poseidonEffect1")
                    G_rp("public/poseidon/poseidonEffect2")
                    self.unLockEffectLayer:removeAllChildrenWithCleanup(true)
                    self.unLockEffectLayer = nil
                    if self.coreSkillMask then
                        self.coreSkillMask:removeAllChildrenWithCleanup(true)
                        self.coreSkillMask = nil
                    end
                    self:initCoreSkill()
                end
            end)
        }))
        local bfgl = G_addOneEff(self.unLockEffectLayer,ccp(G_SW / 2,ofsetY),10,"pdn_unlock_skill_bfg_",{isOne = true,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
    end,2)

    G_DelayTime(self.unLockEffectLayer,function()
        local effBack = function()
           
        end
        local bklz = G_addOneEff(self.unLockEffectLayer,ccp(G_SW / 2,ofsetY),6,"pdn_unlock_skill_bkg_",{callBack = effBack,isOne = true,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
    end,2.5)

    local lock = G_addSp(self.unLockEffectLayer,ccp(G_SW / 2,ofsetY),"pdn_skill_lock.png",{opacity = 0,childNum = 99,anchorCcp=ccp(0.5,0.5)})
    local unlockAinCfg = {
        G_getActionSpawn({  -- 同时执行缩放和旋转
            -- 缩放动画序列
            G_getActionSequence({
                CCEaseInOut:create(CCScaleTo:create(0.3, 0.4), 3),
                CCEaseInOut:create(CCScaleTo:create(0.4, 0.5), 3),
                CCEaseInOut:create(CCScaleTo:create(0.2, 0.4), 3),
                CCEaseInOut:create(CCScaleTo:create(0.2, 0.25), 3),
                CCEaseInOut:create(CCScaleTo:create(0.2, 0.3), 3),
                CCEaseInOut:create(CCScaleTo:create(0.2, 0.15), 3),
                CCEaseInOut:create(CCScaleTo:create(0.1, 0.25), 3),
                CCEaseInOut:create(CCScaleTo:create(0.1, 0.15), 3),
                CCEaseInOut:create(CCScaleTo:create(0.1, 0.25), 3),
                CCEaseInOut:create(CCScaleTo:create(0.1, 0.15), 3),
                CCEaseInOut:create(CCScaleTo:create(0.1, 0), 3),
            }),
            
            -- 旋转动画序列
            G_getActionSequence({
                CCRotateTo:create(0.3, 0),       -- 0-0.3s保持0度
                CCRotateTo:create(0.4, 15),      -- 0.3-0.7s旋转到15度
                CCRotateTo:create(0.2, -15),     -- 0.7-0.9s旋转到-15度
                CCRotateTo:create(0.1, 10),      -- 0.9-1.0s旋转到10度
                CCRotateTo:create(0.1, -10),     -- 1.0-1.1s旋转到-10度
                CCRotateTo:create(0.1, 10),      -- 1.1-1.2s旋转到10度
                CCRotateTo:create(0.1, 10),      -- 1.2-1.3s保持10度
                CCRotateTo:create(0.2, -10),     -- 1.3-1.5s旋转到-10度
                CCRotateTo:create(0.1, 10),      -- 1.5-1.6s旋转到10度
                CCRotateTo:create(0.1, -10),     -- 1.6-1.7s旋转到-10度
                CCRotateTo:create(0.1, 10),      -- 1.7-1.8s旋转到10度
                CCRotateTo:create(0.1, -10),     -- 1.8-1.9s旋转到-10度
                CCRotateTo:create(0.1, 0)       -- 1.9-2.0s回到0度
            }),
            G_getActionSequence({
                CCEaseInOut:create(CCFadeTo:create(0.3, 255), 2)  -- 带缓动的透明度变化
            })
        })
    }
    lock:runAction(unlockAinCfg[1])  -- 运行动画组合
    --黑色遮罩
    --0-0.1 透明度 从0 - 1
    --0.1-3 透明度 1
    --3-3.5 透明度是 1 - 0
    blackMask:runAction(G_getActionSequence({
        CCFadeTo:create(0.1, 180),        -- 0-0.1秒 透明渐变到完全可见
        CCDelayTime:create(2.9),          -- 0.1-3秒 保持可见
        CCFadeTo:create(0.5, 0),          -- 3-3.5秒 渐变透明消失
        CCCallFunc:create(function()      -- 动画完成后移除
            blackMask:removeFromParentAndCleanup(true)
        end)
    }))
end

function poseidonEquipDialog:showUpEffect()
    for k, v in pairs(self.eNodeArr) do
        if v.icon then
            G_addOneEff(v.icon,getCenterPoint(v.icon),10,"pdn_up_skill_eff",{scale= 0.7,isOne = true,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end
    end
end

function poseidonEquipDialog:showTPEffect()
    G_addOneEff(self.bgLayer,ccp(G_SW / 2,G_SH - 348),10,"pdn_up_skill_eff",{childNum = 20,scale= 2,isOne = true,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
end

function poseidonEquipDialog:tick()
    if self.needRefresh == true and not self.showMax then
        if self.lb_time and tolua.cast(self.lb_time, "CCLabelTTF") then
            local time = self.timeData[1] - base.serverTime
            if time > 0 then
                self.lb_time:setString(getlocal("poseidon_skill_cd_time", {GetTimeStrForFleetSlot(time)}))
            else
                self.needRefresh = false
                self:initCoreSkill()
            end
        end
    end
end

function poseidonEquipDialog:dispose()
    G_rj("public/poseidon/pdn_main_bg1.jpg")   
    G_rp("public/poseidon/poseidonEffect3")
     if self.propNode then
        self.propNode.ctrl:dispose()
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end




