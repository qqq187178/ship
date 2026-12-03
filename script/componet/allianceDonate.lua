allianceDonate={}
function allianceDonate:new()
    local nc={
            container,
            require5={}, --5个需求
            pp5={}, --5个对号
            have5={},  --5个当前拥有
            donate5={},--
            exp5={},--
            sid,
            isCommanderCenter,
            layerNum,
            tableView,

            oneKeyDonateItem, -- 一键捐献按钮
          }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function allianceDonate:create(container,idx,layerNum,tableView)
    self.layerNum=layerNum
    self.sid=idx
    self.container=container
    self.tableView=tableView
    local capInSet = CCRect(60, 20, 1, 1);
    local function cellClick(hd,fn,idx)
    end
    local yy=container:getContentSize().height-24
    local reYY=15
    local yy1=container:getContentSize().height-100+reYY
    local yy2=container:getContentSize().height-170+reYY+5
    local yy3=container:getContentSize().height-240+reYY+10
    local yy4=container:getContentSize().height-310+reYY+15
    local yy5=container:getContentSize().height-380+reYY+20
    local yy6=container:getContentSize().height-30+reYY

    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",capInSet,cellClick)
    backSprie:setContentSize(CCSizeMake(container:getContentSize().width-20, 40))
    backSprie:ignoreAnchorPointForPosition(false);
    backSprie:setAnchorPoint(ccp(0.5,0.5));
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:setPosition(ccp(container:getContentSize().width/2,yy));
    container:addChild(backSprie)
    
    local lbX1=40
    local lbX2=120
    local lbX3=220
    local lbX4=320
    local lbX5=400
    local lbX6=520
    
    local titleColor=G_ColorGreen
    local fontSize = 20
    local lbX2Width = 80
    local lbX3Width = 85+20
    if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="nl" then
        fontSize = 16
        lbX2 = 130
        lbX2Width = 110
    elseif G_getCurChoseLanguage()=="en" then
        fontSize = 16
        lbX2 = 130
        lbX2Width = 110
        lbX3=230
        lbX3Width = 80
    elseif G_getCurChoseLanguage()=="ru" then
        fontSize = 16
        lbX4=310
        lbX5=410
    end

    local typeLb=GetTTFLabel(getlocal("resourceType"),fontSize)
    typeLb:setAnchorPoint(ccp(0.5,0.5))
    typeLb:setPosition(ccp(lbX1,yy))
    container:addChild(typeLb)
    typeLb:setColor(titleColor)

    local resourceLb=GetTTFLabelWrap(getlocal("resourceRequire"),fontSize,CCSizeMake(lbX2Width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    resourceLb:setAnchorPoint(ccp(0.5,0.5))
    resourceLb:setPosition(ccp(lbX2,yy))
    container:addChild(resourceLb)
    resourceLb:setColor(titleColor)
  
    local haveLb=GetTTFLabelWrap(getlocal("resourceOwned"),fontSize,CCSizeMake(lbX3Width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    haveLb:setAnchorPoint(ccp(0.5,0.5))
    haveLb:setPosition(ccp(lbX3,yy))
    container:addChild(haveLb)
    haveLb:setColor(titleColor)
    
    local rGoldSp=CCSprite:createWithSpriteFrameName("resourse_normal_gold.png")
    rGoldSp:setAnchorPoint(ccp(0.5,0.5))
    rGoldSp:setPosition(ccp(lbX1,yy1))
    rGoldSp:setScale(0.5)
    container:addChild(rGoldSp)
    
    local r1Sp=CCSprite:createWithSpriteFrameName("resourse_normal_metal.png")
    r1Sp:setAnchorPoint(ccp(0.5,0.5))
    r1Sp:setPosition(ccp(lbX1,yy2))
    r1Sp:setScale(0.5)
    container:addChild(r1Sp)
    
    
    local r2Sp=CCSprite:createWithSpriteFrameName("resourse_normal_oil.png")
    r2Sp:setAnchorPoint(ccp(0.5,0.5))
    r2Sp:setPosition(ccp(lbX1,yy3))
    r2Sp:setScale(0.5)
    container:addChild(r2Sp)
    
    local r3Sp=CCSprite:createWithSpriteFrameName("resourse_normal_silicon.png")
    r3Sp:setAnchorPoint(ccp(0.5,0.5))
    r3Sp:setPosition(ccp(lbX1,yy4))
    r3Sp:setScale(0.5)
    container:addChild(r3Sp)
    
    local r4Sp=CCSprite:createWithSpriteFrameName("resourse_normal_uranium.png")
    r4Sp:setAnchorPoint(ccp(0.5,0.5))
    r4Sp:setPosition(ccp(lbX1,yy5))
    r4Sp:setScale(0.5)
    container:addChild(r4Sp)


    self.everyHeight = 65
    --需要
    for i=1,5,1 do
        local count=allianceVoApi:getDonateCount(i)+1
        if count>allianceVoApi:getDonateMaxNum() then
            count=allianceVoApi:getDonateMaxNum()
        end
        local needR1Lb=GetTTFLabel(FormatNumber(playerCfg["allianceDonateResources"][count]),G_t6)
        needR1Lb:setAnchorPoint(ccp(0.5,0.5))
        needR1Lb:setPosition(ccp(lbX2,yy6-self.everyHeight *i))
        container:addChild(needR1Lb)
        self.require5[i]=needR1Lb
    end
    --经验
    for i=1,5,1 do
        local count=allianceVoApi:getDonateCount(i)+1
        if count>allianceVoApi:getDonateMaxNum() then
            count=allianceVoApi:getDonateMaxNum()
        end
        local addStr = "+"..playerCfg["allianceDonate"][count][1]
        if idx==16 then
            addStr="+0"
        end
        local needR1Lb=GetTTFLabel(addStr,G_t6)
        needR1Lb:setAnchorPoint(ccp(0.5,0.5))
        needR1Lb:setPosition(ccp(lbX4,yy6-self.everyHeight *i))
        container:addChild(needR1Lb)
        self.exp5[i]=needR1Lb
    end
    --贡献
    for i=1,5,1 do
        local count=allianceVoApi:getDonateCount(i)+1
        if count>allianceVoApi:getDonateMaxNum() then
            count=allianceVoApi:getDonateMaxNum()
        end
        local needR1Lb=GetTTFLabel("+"..playerCfg["allianceDonate"][count][2],G_t6)
        needR1Lb:setAnchorPoint(ccp(0.5,0.5))
        needR1Lb:setPosition(ccp(lbX5,yy6-self.everyHeight *i))
        container:addChild(needR1Lb)
        self.donate5[i]=needR1Lb
    end
    
    local xxxadd=20

    local haveRGoldLb=GetTTFLabel(FormatNumber(playerVoApi:getGold()),G_t6)
    haveRGoldLb:setAnchorPoint(ccp(0.5,0.5))
    haveRGoldLb:setPosition(ccp(lbX3+xxxadd,yy1+5))
    container:addChild(haveRGoldLb)

    local haveR1Lb=GetTTFLabel(FormatNumber(playerVoApi:getR1()),G_t6)
    haveR1Lb:setAnchorPoint(ccp(0.5,0.5))
    haveR1Lb:setPosition(ccp(lbX3+xxxadd,yy2+5))
    container:addChild(haveR1Lb)
    
    local haveR2Lb=GetTTFLabel(FormatNumber(playerVoApi:getR2()),G_t6)
    haveR2Lb:setAnchorPoint(ccp(0.5,0.5))
    haveR2Lb:setPosition(ccp(lbX3+xxxadd,yy3+5))
    container:addChild(haveR2Lb)
    
    local haveR3Lb=GetTTFLabel(FormatNumber(playerVoApi:getR3()),G_t6)
    haveR3Lb:setAnchorPoint(ccp(0.5,0.5))
    haveR3Lb:setPosition(ccp(lbX3+xxxadd,yy4+5))
    container:addChild(haveR3Lb)
    
    local haveR4Lb=GetTTFLabel(FormatNumber(playerVoApi:getR4()),G_t6)
    haveR4Lb:setAnchorPoint(ccp(0.5,0.5))
    haveR4Lb:setPosition(ccp(lbX3+xxxadd,yy5+5))
    container:addChild(haveR4Lb)
    self.have5[1]=haveRGoldLb
    self.have5[2]=haveR1Lb
    self.have5[3]=haveR2Lb
    self.have5[4]=haveR3Lb
    self.have5[5]=haveR4Lb
    
    local result,results,have=allianceVoApi:checkAllianceDonate(self.sid)
    --满足条件的对错号
    for i=1,5,1 do
        local p1Sp;
        if results[i]==true then
            p1Sp=CCSprite:createWithSpriteFrameName("IconCheck.png")
        else
            p1Sp=CCSprite:createWithSpriteFrameName("IconFault.png")
        end
        self.pp5[i]={results[i],p1Sp}
        p1Sp:setAnchorPoint(ccp(0.5,0.5))
      
        p1Sp:setPosition(ccp(lbX3-30,yy6-self.everyHeight *i))

        container:addChild(p1Sp)
    end

    
    --经验
    local expLb=GetTTFLabel(getlocal("alliance_skill"),fontSize)
    expLb:setAnchorPoint(ccp(0.5,0.5))
    expLb:setPosition(ccp(lbX4,yy))
    container:addChild(expLb)
    expLb:setColor(titleColor)
    
    --贡献
    local contributionLb=GetTTFLabel(getlocal("alliance_contribution"),fontSize)
    contributionLb:setAnchorPoint(ccp(0.5,0.5))
    contributionLb:setPosition(ccp(lbX5+10,yy))
    container:addChild(contributionLb)
    contributionLb:setColor(titleColor)
    
    --操作
    local operatorLb=GetTTFLabel(getlocal("alliance_list_scene_operator"),fontSize)
    operatorLb:setAnchorPoint(ccp(0.5,0.5))
    operatorLb:setPosition(ccp(lbX6,yy))
    container:addChild(operatorLb)
    operatorLb:setColor(titleColor)
    
    
    local function donate(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        if self.tableView and self.tableView:getScrollEnable()==true and self.tableView:getIsScrolled()==false then
            require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
            allianceSmallDialog:allianceDonateDialog("PanelHeaderPopup.png",CCSizeMake(600,680+10),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,nil,tag,self.sid)
        end
    end
    for i=1,5,1 do
        local buttonName1="BtnCancleSmall.png"
        local buttonName2="BtnCancleSmall_Down.png"
        -- if idx~=0 then
        --     if tonumber(allianceSkillCfg[idx].allianceUnlockLevel)>allianceVoApi:getSelfAlliance().level then
        --         buttonName1="DisableBtnGraySmall.png"
        --         buttonName2="DisableBtnGraySmall_Down.png"
        --     end
        -- end
        local donateItem = GetButtonItem(buttonName1,buttonName1,buttonName2,donate,i,getlocal("donateTTF"),28)
        donateItem:setScale(0.6)
        local donateMenu=CCMenu:createWithItem(donateItem);
        donateMenu:setPosition(ccp(lbX6,yy6-i*self.everyHeight ))
        donateMenu:setTouchPriority(-(self.layerNum-1)*20-2);
        container:addChild(donateMenu)
        
        if idx~=0 then
            if tonumber(allianceSkillCfg[idx].allianceUnlockLevel)>allianceVoApi:getSelfAlliance().level then
                donateItem:setEnabled(false)
            end
            if allianceSkillVoApi:getAllSkills()[idx] and allianceSkillVoApi:getAllSkills()[idx].level and allianceSkillVoApi:getAllSkills()[idx].level>=allianceVoApi:getMaxLevel() then
                donateItem:setEnabled(false)
            end
        else
            if allianceVoApi:getSelfAlliance().level>=allianceVoApi:getMaxLevel() then
                donateItem:setEnabled(false)
            end
        end

        if allianceSkillVoApi:getSillIsLock(self.sid)==1 then
            donateItem:setEnabled(false)
        end
    end

    -- 一键捐献
    local function oneKeyDonateFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function nilFunc()
        end
        -- 判断vip等级
        if playerVoApi:getVipLevel()<=0 then
            local function buyGems()
                if G_checkClickEnable()==false then
                    do return end
                end
                vipVoApi:showRechargeDialog(self.layerNum+1)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nilFunc,getlocal("dialog_title_prompt"),getlocal("chooseTypeiswrong"),nil,self.layerNum+1,nil,nil,buyGems,getlocal("confirm"),getlocal("activity_heartOfIron_goto"))
            do return end
        end

        -- 是否有资格捐献
        if allianceVoApi:isCanDonate()==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8058"),30)
            do return end
        end

        -- 当前vip等级最大的捐献次数
        local maxDonateNum = allianceVoApi:getDonateMaxNum()
        -- 可捐献次数
        local canDonateNum = 0
        -- 存储五种资源的捐献index
        local donateIndexTb = {}
        -- 遍历五种资源，统计可捐献次数
        for i=1,5 do
            local index = allianceVoApi:getDonateCount(i)
            local num = maxDonateNum - index
            canDonateNum = canDonateNum + num
            donateIndexTb[i] = index
        end
        -- 判断是否还有捐献次数
        if canDonateNum<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oneKeyCanNotDonate"),30)
            do return end
        end

        -- 当前拥有钻石数
        local haveGems = playerVoApi:getGems()
        -- 需要钻石
        local costGems = 0
        -- 捐献消耗最少的一次需要多少钻石
        local minNeedGems = 1000
        -- 是否终端循环
        local bRet = false
        -- 可捐献多少次
        local donateNum = 0
        -- index:第几轮捐献   resId:哪种捐献 
        for index=1,maxDonateNum do
            if bRet==true then
                break
            end
            for resId=1,5 do
                if index>donateIndexTb[resId] then
                    local needGems = playerCfg.allianceDonateGold[index]
                    if needGems<minNeedGems then
                        minNeedGems = needGems
                    end
                    costGems = costGems + needGems
                    if costGems>haveGems then
                        costGems = costGems - needGems
                        break
                    end
                    donateNum = donateNum + 1
                end
            end
        end
    
        -- 捐献
        local function donateCallBack()
            local function serverOneKeyDonate(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    local donateCount = sData.data.execnt -- 捐献次数
                    local exitCode = tonumber(sData.data.exitcode) -- 中途停止的错误码
                    -- 中途停止并且一次也没有执行 则提示错误码
                    if exitCode~=0 and donateCount<=0 then
                        local showTip = getlocal("backstage"..(0-exitCode))
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),showTip,28)
                        do return end
                    end
                    local alliance=allianceVoApi:getSelfAlliance()
                    local lastDonateTime=alliance.lastDonateTime -- 最近捐献时间
                    local sid = self.sid -- 科技id
                    local point = 0 -- 军团资金总量
                    if sData.data.reward and sData.data.point then
                        point = tonumber(sData.data.point)
                    end
                    local getPoint = 0 -- 军团资金变化量
                    if sData.data.reward and sData.data.reward.point then
                        getPoint = tonumber(sData.data.reward.point)
                    end
                    local donateTime=sData.data.raising_at
                    local totalDonate=sData.data.raising
                    local weekDonate=sData.data.weekraising
                    local level=0
                    local exp=0
                    local skill={}
                    if sData.data.alliance then
                        if sData.data.alliance.skills then
                            skill=sData.data.alliance.skills
                            for m,n in pairs(skill) do
                                sid=tonumber(m) or tonumber(RemoveFirstChar(m))
                                level=tonumber(n[1]) or 0
                                exp=tonumber(n[2]) or 0
                            end
                        else
                            skill=sData.data.alliance
                            level=tonumber(skill.level) or 0
                            exp=tonumber(skill.level_point) or 0
                        end
                    end

                    local oldLevel
                    local selfAlliance=allianceVoApi:getSelfAlliance()
                    local oldMaxnum=selfAlliance.maxnum
                    if sid==0 then 
                        oldLevel=selfAlliance.level
                    else
                        oldLevel=allianceSkillVoApi:getSkillLevel(sid)
                    end

                    -- 扣除捐献费用
                    local usedGems = 0
                    if sData.data and sData.data.usedGems then
                        usedGems = tonumber(sData.data.usedGems)
                    end
                    local diffGems = playerVoApi:getGems()-usedGems
                    playerVoApi:setValue("gems",diffGems)

                    -- 捐献数据更新
                    local params={}
                    local uid=playerVoApi:getUid()
                    params[1]=uid
                    params[2]=totalDonate -- 全部贡献
                    params[3]=weekDonate -- 周贡献
                    params[4]=sid -- 科技id
                    params[5]=level -- 科技等级
                    params[6]=exp -- 科技当前经验
                    params[7]=donateTime -- 捐献时间
                    if point then
                        params[8]=point
                        local updateData={point=point}
                        allianceVoApi:formatSelfAllianceData(updateData)
                    end

                    -- 获得奖励的字符串
                    local rewardStr=getlocal("daily_lotto_tip_10")
                    -- 奖励名称
                    local name = ""
                    -- 奖励种类数
                    local rewardCount = 0
                    -- 第一种奖励字符串前面不需要加逗号，之后的需要加逗号
                    local markStr = ","
                    -- 更新科技等级
                    if sid==0 then
                        allianceVoApi:setAllianceLevel(level)
                        allianceVoApi:setAllianceExp(exp)
                    else
                        allianceSkillVoApi:setSkillLevel(sid,level)
                        allianceSkillVoApi:setSkillExp(sid,exp)
                    end
                    if getPoint and getPoint>0 then
                        name=getlocal("alliance_skill")
                        rewardStr = rewardStr..name.." x"..getPoint
                        rewardCount = rewardCount + 1 
                    end

                    -- 更新全部贡献和周贡献
                    allianceMemberVoApi:setDonate(uid,totalDonate)
                    allianceMemberVoApi:setWeekDonate(uid,donateTime,weekDonate)
                    if getPoint and getPoint>0 then
                        name = getlocal("alliance_contribution")
                        -- 不是第一个奖励，需要加逗号隔开
                        if rewardCount~=0 then
                            rewardStr = rewardStr..markStr
                        end
                        rewardStr = rewardStr..name.." x"..getPoint
                        rewardCount = rewardCount + 1 
                    end

                    -- 更新声望
                    local honors = 0
                    if sData.data.reward and sData.data.reward.honor then
                        honors = tonumber(sData.data.reward.honor)
                    end
                    if honors and honors>0 then
                        playerVoApi:setValue("honors",playerVoApi:getHonors()+honors)
                        name=getItem("honors","u")
                        if rewardCount~=0 then
                            rewardStr = rewardStr..markStr
                        end
                        rewardStr = rewardStr..name.." x"..honors
                        rewardCount = rewardCount + 1 
                    end

                    -- 更新荣誉勋章
                    local honourMedal = 0
                    if sData.data.reward and sData.data.reward["p19"] then
                        honourMedal = tonumber(sData.data.reward["p19"])
                    end
                    if honourMedal and honourMedal>0 then
                        -- 加入背包
                        bagVoApi:addBag(19,honourMedal)
                        name = getItem("p19","p")
                        if rewardCount~=0 then
                            rewardStr = rewardStr..markStr
                        end
                        rewardStr = rewardStr..name.." x"..honourMedal
                        rewardCount = rewardCount + 1 
                    end

                    -- 军团资金
                    local allianceCapital = 0
                    if getPoint and getPoint>0 then
                        name = getlocal("alliance_funds")
                        if rewardCount~=0 then
                            rewardStr = rewardStr..markStr
                        end
                        rewardStr = rewardStr..name.." x"..getPoint
                        rewardCount = rewardCount + 1 
                    end

                    local keyTb = {}
                    if sData.data and sData.data.rc then
                        keyTb = sData.data.rc
                    end
                    for k,v in pairs(keyTb) do
                        -- 更新捐献时间与次数
                        allianceVoApi:donateRefreshData(donateTime,k,v)
                    end
                    allianceVoApi:apointRefreshData(1,sData.data)
                    -- 更新数据
                    chatVoApi:sendUpdateMessage(9,params,playerVoApi:getPlayerAid()+1)

                    G_isRefreshAllianceMemberTb=true
                    local function showTip1()
                        if rewardStr~=getlocal("daily_lotto_tip_10") then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rewardStr,28)
                        end
                    end
                    local function showTip2()
                        if level>oldLevel then
                            if sid==0 then
                                local newAlliance=allianceVoApi:getSelfAlliance()
                                local newMaxnum=newAlliance.maxnum
                                local isUnlockSkill=false
                                for k,v in pairs(allianceSkillCfg) do
                                    if tostring(v.allianceUnlockLevel)==tostring(level) then
                                        isUnlockSkill=true
                                    end
                                end
                                local tipStr=""
                                tipStr=getlocal("alliance_levelup",{level})
                                if newMaxnum>oldMaxnum then
                                    tipStr=tipStr..","..getlocal("alliance_levelup_unlock_maxnum")
                                end
                                if isUnlockSkill then
                                    tipStr=tipStr..","..getlocal("alliance_levelup_unlock_newskill")
                                end
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28)
                            else
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_levelup_skill",{getlocal(allianceSkillCfg[sid].name),level}),28)
                            end
                        end
                    end
                    local callFunc1=CCCallFuncN:create(showTip1)
                    local delay=CCDelayTime:create(0.5)
                    local callFunc2=CCCallFuncN:create(showTip2)
                    local acArr=CCArray:create()
                    acArr:addObject(callFunc1)
                    acArr:addObject(delay)
                    acArr:addObject(callFunc2)
                    local seq=CCSequence:create(acArr)
                    local runActionSp = CCSprite:createWithSpriteFrameName("BtnCancleSmall.png")
                    runActionSp:setPosition(ccp(-9999,-9999))
                    runActionSp:setVisible(false)
                    container:addChild(runActionSp)
                    runActionSp:runAction(seq)
                    local vo = activityVoApi:getActivityVo("fundsRecruit")
                    if vo~=nil and activityVoApi:isStart(vo)==true then
                        acFundsRecruitVoApi:updateAllianceDonateCount(donateCount)
                        acFundsRecruitVoApi:updateGoldDonateCount(donateCount)
                    end
                    if chapterTaskVoApi then
                        chapterTaskVoApi:addTaskProgressByType("jq14",donateCount)
                    end
                    -- 刷新按钮状态
                    self:refreshOneKeyDonate()
                end
            end
            local ssid = self.sid
            if ssid==0 then
                ssid="alliance"
            else
                if tonumber(ssid)==16 then
                    ssid=99
                end
                ssid="s"..ssid
            end
            socketHelper:oneKeyDonate(playerVoApi:getPlayerAid(),playerVoApi:getUid(),ssid,serverOneKeyDonate)
        end
        
        -- 钻石不够一次捐献的 提示充值
        if donateNum<=0 and haveGems>=0 then
            local function buyGems()
                if G_checkClickEnable()==false then
                    do return end
                end
                vipVoApi:showRechargeDialog(self.layerNum+1)
            end
            local ca = costGems-playerVoApi:getGems()
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nilFunc,getlocal("dialog_title_prompt"),getlocal("oneKeyDonateGemsNotEnough"),nil,self.layerNum+1,nil,nil,buyGems,getlocal("confirm"),getlocal("activity_heartOfIron_goto"))
        else
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),donateCallBack,getlocal("dialog_title_prompt"),getlocal("sureAndDonate",{costGems,donateNum}),nil,self.layerNum+1)
        end
    end 

    local posY = 75
    if G_VisibleSizeHeight<1136 then
        posY = 55
    end
    -- 判断是否还可以捐献
    if base.oneKeyDonateSwitch==1 then
        self.oneKeyDonateItem = GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",oneKeyDonateFunc,nil,getlocal("oneKeyDonate"),G_getLS(25,22))
        -- self.oneKeyDonateItem:setScale(0.8)
        self.oneKeyDonateItem:setEnabled(false)
        local oneKeyDonateMenu=CCMenu:createWithItem(self.oneKeyDonateItem)
        
        oneKeyDonateMenu:setPosition(ccp(container:getContentSize().width/2,posY))
        oneKeyDonateMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        container:addChild(oneKeyDonateMenu)
        -- 刷新一键捐献按钮
        self:refreshOneKeyDonate()
        eventDispatcher:addEventListener("alliance.donate.oneKeyDonate",self.refreshOneKeyDonate)
    end

    local isLock=allianceSkillVoApi:getSillIsLock(self.sid)==1
    if isLock==true then
        self.oneKeyDonateItem:setVisible(false)

        local tipLb=GetTTFLabelWrap(getlocal("skill_lock"),fontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        tipLb:setAnchorPoint(ccp(0.5,0.5))
        tipLb:setPosition(container:getContentSize().width*0.5,posY)
        container:addChild(tipLb)
        tipLb:setColor(G_ColorRed)
    end

    local selfAlliance = allianceVoApi:getSelfAlliance()
    if selfAlliance and (tonumber(selfAlliance.role) == 1 or tonumber(selfAlliance.role) == 2) then
        if isLock==true then
            btnStr="skill_lock_btn2"
        else
            btnStr="skill_lock_btn1"
        end
        local function clkHandler()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data then
                    allianceSkillVoApi:setSkillLock(sData.data.lockedSkills) 

                    local bstr
                    if isLock==true then
                        bstr="skill_lock_btn1"
                    else
                        bstr="skill_lock_btn2"
                    end
                    local tabBtnLabel=tolua.cast(self.lockItem:getChildByTag(11),"CCLabelTTF")
                    tabBtnLabel:setString(getlocal(bstr))
                end
            end
            socketHelper:alliance_setkjlock(isLock==true and 0 or 1, self.sid+1, realSwitchSubTab)
        end
        local lockItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",clkHandler,1,getlocal(btnStr),25,11)
        lockItem:setAnchorPoint(ccp(1,0.5))
        lockItem:setScale(0.8)
        self.lockItem=lockItem
        local lockMenu=CCMenu:createWithItem(lockItem)
        lockMenu:setPosition(container:getContentSize().width-20,posY)
        lockMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        container:addChild(lockMenu)
    end
end

-- 刷新一键捐献的按钮状态
function allianceDonate:refreshOneKeyDonate()
    -- 判断是否还可以捐献
    if base.oneKeyDonateSwitch==1 then
        if self and self.oneKeyDonateItem then 
            -- 当前科技未开启，则不可使用一键捐献
            if self.sid>0 and tonumber(allianceSkillCfg[self.sid].allianceUnlockLevel)>allianceVoApi:getSelfAlliance().level then
                self.oneKeyDonateItem:setEnabled(false)
            elseif self.sid==0 and allianceVoApi:getSelfAlliance().level>=allianceVoApi:getMaxLevel() then
                self.oneKeyDonateItem:setEnabled(false)
            elseif self.sid>0 and allianceSkillVoApi:getAllSkills()[self.sid] and allianceSkillVoApi:getAllSkills()[self.sid].level and allianceSkillVoApi:getAllSkills()[self.sid].level>=allianceVoApi:getMaxLevel() then
                self.oneKeyDonateItem:setEnabled(false)
            else
                -- 当前vip等级最大的捐献次数
                local maxDonateNum = allianceVoApi:getDonateMaxNum()
                -- 可捐献次数
                local canDonateNum = 0
                -- 遍历五种资源，统计可捐献次数
                for i=1,5 do
                    local num = maxDonateNum - allianceVoApi:getDonateCount(i)
                    canDonateNum = canDonateNum + num
                end
                -- 可捐献次数大于0
                if canDonateNum>0 then
                    self.oneKeyDonateItem:setEnabled(true)
                else
                    self.oneKeyDonateItem:setEnabled(false)
                end
            end
        end
    end
end

function allianceDonate:tick()
    --四个需求
    local reTb1,reTb2,reTb3=allianceVoApi:getAllianceDonateRequire(self.sid)
    --[[
    tolua.cast(self.require5[1],"CCLabelTTF"):setString(FormatNumber(reTb1[1]))
    tolua.cast(self.require5[2],"CCLabelTTF"):setString(FormatNumber(reTb1[2]))
    tolua.cast(self.require5[3],"CCLabelTTF"):setString(FormatNumber(reTb1[3]))
    tolua.cast(self.require5[4],"CCLabelTTF"):setString(FormatNumber(reTb1[4]))
    tolua.cast(self.require5[5],"CCLabelTTF"):setString(FormatNumber(reTb1[5]))
    ]]
    for k,v in pairs(self.require5) do
        local requireLb=tolua.cast(v,"CCLabelTTF")
        if requireLb~=nil and reTb1 and reTb1[k] then
            requireLb:setString(FormatNumber(reTb1[k]))
        end
    end
    for k,v in pairs(self.exp5) do
        local haveLb=tolua.cast(v,"CCLabelTTF")
        if haveLb~=nil and reTb2 and reTb2[k] then
            haveLb:setString("+"..reTb2[k])
        end
    end
    for k,v in pairs(self.donate5) do
        local haveLb=tolua.cast(v,"CCLabelTTF")
        if haveLb~=nil and reTb3 and reTb3[k] then
            haveLb:setString("+"..reTb3[k])
        end
    end
    
    local result,results,have=allianceVoApi:checkAllianceDonate(self.sid)
    for k,v in pairs(self.pp5) do
         if results[k]~=self.pp5[k][1] then
              local p1Sp
              if results[k]==true then
                 p1Sp=CCSprite:createWithSpriteFrameName("IconCheck.png")
              else
                 p1Sp=CCSprite:createWithSpriteFrameName("IconFault.png")
              end
              p1Sp:setAnchorPoint(ccp(0.5,0.5))
              local reYY=15
              local yy6=self.container:getContentSize().height-30+reYY
              p1Sp:setPosition(ccp(220-30,yy6-65*k))
              self.container:addChild(p1Sp)
              if self.pp5[k][2]~=nil then
                  self.pp5[k][2]:removeFromParentAndCleanup(true)
                  self.pp5[k]=nil
                  self.pp5[k]={results[k],p1Sp}
              end
         end
    end
    
    for k,v in pairs(self.have5) do
        local haveLb=tolua.cast(v,"CCLabelTTF")
        if haveLb~=nil and have and have[k] then
            haveLb:setString(FormatNumber(have[k]))
        end
    end

end

function allianceDonate:dispose() --释放方法

    self.container=nil
    for k,v in pairs(self.pp5) do
         k=nil
         v=nil
    end
    self.pp5=nil
    for k,v in pairs(self.have5) do
         k=nil
         v=nil
    end
    self.have5=nil
    for k,v in pairs(self.require5) do
        v=nil
    end
    self.require5=nil
    for k,v in pairs(self.donate5) do
        v=nil
    end
    self.donate5=nil
    for k,v in pairs(self.exp5) do
        v=nil
    end
    self.exp5=nil
    self.oneKeyDonateItem = nil -- 一键捐献按钮
    eventDispatcher:removeEventListener("alliance.donate.oneKeyDonate",self.refreshOneKeyDonate)
    self=nil
end
