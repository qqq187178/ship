acLighttowerTab1New=commonDialog:new()

function acLighttowerTab1New:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self
	return nc
end	

function acLighttowerTab1New:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.boxPosTb={}

    self:initView()
    return self.bgLayer
end

function acLighttowerTab1New:initView()
    -- 背景
    G_addSp_noPlist(self.bgLayer,"public/acLightTower/acLighttower_bkg.jpg",ccp(G_SW/2,G_SH-80),{anchorCcp=ccp(0.5,1), childNum=0})
    -- banner
    local backSprie = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-80), "acLighttower_topBg.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1, noTouch=true})

    local vo = acLighttowerVoApi:getAcVo()
    if vo then
        -- 活动时间
        local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
        local fontSize = G_getLS(20, 18)
        local timeLb1 = G_addWrapLb(backSprie, ccp(G_getW(backSprie)/2, G_getH(backSprie)-98), getlocal("activity_timeLabel"), fontSize, G_SW - 20, {anchorCcp=ccp(0.5, 0), lbType="center", fColor=G_subTitleColor, childNum=2})
        local timeLb2 = G_addWrapLb(backSprie, ccp(G_getW(backSprie)/2, G_getH(backSprie)-100), timeStr, fontSize, G_SW - 20, {anchorCcp=ccp(0.5, 1), lbType="center", childNum=2})
    end
    -- i
    G_addInfoBtn(backSprie, self.layerNum, ccp(G_getW(backSprie) - 40, G_getH(backSprie)-99), 6, "ac_lighttower_tab1_info", {childNum=3, labelCanScroll=true, anchorCcp=ccp(0.5, 0.5), paramTb={{}, {}}})

    self:initTop()
    self:initMid()

    self:updateUI()
end

function acLighttowerTab1New:initTop()
    if self.topLayer then
        self.topLayer:removeFromParentAndCleanup(true)
        self.topLayer = nil
    end
    self.topLayer = CCLayer:create()
    self.topLayer:setAnchorPoint(ccp(0,0))
    self.topLayer:setPosition(0, 0)
    self.topLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bgLayer:addChild(self.topLayer, 2)

    -- 宝箱进度条
    local percent = self:getPercentageValue()
        
    local barX,barY = G_SW/2-10, G_SH-295
    local barName1 = "acLighttower_barBg.png"
    local barName2 = "acLighttower_bar.png"
    AddProgramTimer(self.topLayer,ccp(barX,barY),11,12,nil,barName1,barName2,13,1,1)
    local proBar = tolua.cast(self.topLayer:getChildByTag(11),"CCProgressTimer")
    proBar:setPercentage(percent)

    -- 宝箱节点
    self:addScheduleBox(proBar)

    -- 进度描述
    local bg1 = G_addSp(self.topLayer, ccp(15, G_SH-220), "acLighttower_lbBg.png", {anchorCcp=ccp(0, 0.5), childNum=1, noTouch=true})
    local allLb = G_addLb(bg1, ccp(10, G_getH(bg1)/2), getlocal("ac_lighttower_tab1_allServer",{}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
    self.allLb=allLb
    local bg2 = G_addSp(self.topLayer, ccp(15, G_SH-250), "acLighttower_lbBg.png", {anchorCcp=ccp(0, 0.5), childNum=1, noTouch=true})
    local priLb = G_addLb(bg2, ccp(10, G_getH(bg2)/2), getlocal("ac_lighttower_tab1_persion",{}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
    self.priLb=priLb
end

-- 当前进度百分比
function acLighttowerTab1New:getPercentageValue()
    local vo = acLighttowerVoApi:getAcVo()
    local taskList = vo.allReward
    local curSch = vo.allServerNum or 0 -- 当前总贡献度

    local len = SizeOfTable(taskList)
    local maxPoint = 0
    for k, v in pairs(taskList) do
        maxPoint = maxPoint + v[1]
    end

	local curPoint= math.min(curSch, maxPoint)
	local function gerNexNum(i1)
		if i1<1 then
			return 0
		end
        local v = 0
        for k = 1, i1, 1 do
            v = v + taskList[k][1]
        end
		return v
	end

	local function getPer()
		local pW=100/len
		local per=0
		for i=1,len,1 do
			local preNum=gerNexNum(i-1)
			local curNum=gerNexNum(i)
			
			if curPoint>=curNum then
				per=per+pW
			else
				per=per+(curPoint-preNum)/(curNum-preNum)*pW
				return per
			end
		end
		return per
	end
	local percent = getPer()
	return percent
end

function acLighttowerTab1New:addScheduleBox(parent)
    local vo = acLighttowerVoApi:getAcVo()
    local taskList = vo.allReward
    local curN = vo.allServerNum or 0 -- 当前总贡献度

    local awardTbSize = SizeOfTable(taskList)
    local maxPoint = 0
    for k, v in pairs(taskList) do
        maxPoint = maxPoint + v[1]
    end

    local perW = G_getW(parent)/awardTbSize
    local function boxTouch(object, name, tag)
        local vo = acLighttowerVoApi:getAcVo()
        local boxIndex = tag - 1000
        local rFlag = vo.taInfoTb[boxIndex] or 0
        local sch = vo.allServerNum or 0
        local tCfg = taskList[boxIndex]
        local need = 0
        for i=1, boxIndex, 1 do
            need = need + taskList[i][1]
        end

        local tipStr = ""
        if rFlag == 0 and sch >= need then      
            -- 领奖
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.lighttower then
                    acLighttowerVoApi:updata(sData.data.lighttower)
                    self:updateUI()
                    local award = FormatItem(sData.data.reward,true)
                    G_showRewardTip(award,true)
                    for k,v in pairs(award) do
                        G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                    end
                end
            end
            socketHelper:getLighttowerLayerreward(boxIndex,realSwitchSubTab)
        else
            -- 奖励预览
            -- local function btnCallFunc()

            -- end
            -- G_showReward4(self.layerNum+1, CCSizeMake(560, 560), getlocal("confirm"), btnCallFunc, tCfg[2], getlocal("ac_fhjtb_lb_scheduleRewardTitle"), true, nil, params)

            G_showReward5(self.layerNum+1, CCSizeMake(570, 400), getlocal("alliance_rewardlist_pro"),taskList[boxIndex][2],getlocal("activity_dlbz_ver4_see"), 4, {showProNum=true})
        end

    end
    local boxY = G_getH(parent)/2

    for i = 1, awardTbSize, 1 do
        local needSchedule = 0 -- 目标进度
        for ii = 1, i, 1 do
            needSchedule = needSchedule + taskList[ii][1]
        end

        local boxX = i * perW
        local rFlag = vo.taInfoTb[i]

        -- 宝箱
        local boxPic = "acLighttower_box.png"
        if rFlag == 0 then
        else -- 领过的
            boxPic = "acLighttower_boxOpen.png"
        end

        local boxSp = G_addSp(parent, ccp(boxX, boxY+10), boxPic, {anchorCcp=ccp(0.5, 0.5), childNum=2, tag=1000+i, layerNum=self.layerNum, callFun=boxTouch, touchNum=2})
        boxSp:setScale(60/G_getW(boxSp))
        -- 光效
        local boxEffSp = G_addSp(boxSp, getCenterPoint(boxSp), "AperturePhoto.png", {anchorCcp=ccp(0.5, 0.5), childNum=-1, noTouch=true})
        boxEffSp:setVisible(false)
        boxEffSp:setScale(70/G_getW(boxEffSp))
        if rFlag == 0 and curN >= needSchedule then
            boxEffSp:setVisible(true)
        end
        self.boxPosTb[i] = ccp(boxX, G_getPy(boxSp)+G_getPy(parent))
        local scoreNumLb = G_addLb(parent, ccp(boxX, -30), needSchedule, 18, {anchorCcp=ccp(0.5, 0.5), childNum=1})
    end
end

function acLighttowerTab1New:initMid()
    local vo = acLighttowerVoApi:getAcVo()
    local allServerRewardTb=vo.allReward
    local allLen=SizeOfTable(allServerRewardTb)
    local pRewarTb=vo.specialReward

    local botBg = G_addSp(self.bgLayer, ccp(G_SW/2, 70), "acLighttower_botBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=4, noTouch=true})
    botBg:setOpacity(0)
    local btnY = 43
    local function showAward(idx)
        local vo = acLighttowerVoApi:getAcVo()
        if idx==10 then
            --个人奖励展示
            require "luascript/script/game/scene/gamedialog/activityAndNote/acLighttowerHistoryDialog"
            local function callFunc()
                if G_checkCanRrefreshAfterRequest(self, {layerType = "CCLayer"}) == true then
                    self:updateUI()
                end
            end
            local td = acLighttowerHistoryDialog:new()
            local params = {layerNum = self.layerNum + 1, titleStr = getlocal("super_weapon_challenge_reward_preview"), closeCallBack=callFunc, width = 540, height = 794, noTouch=true}
            td:init(params)
        -- elseif idx==11 then
        --     -- 终极大奖
        --     local function callFun()
        --         local function realSwitchSubTab(fn,data)
        --             local ret,sData=base:checkServerData(data)
        --             if ret==true and sData.data.lighttower then
        --                 acLighttowerVoApi:updata(sData.data.lighttower)
        --                 self:updateUI()
        --                 local award = FormatItem(sData.data.reward,true)
        --                 G_showRewardTip(award,true)
        --                 for k,v in pairs(award) do
        --                     G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
        --                 end
        --             end
        --         end
        --         socketHelper:getLighttowerFinalgift(realSwitchSubTab)
        --     end
        --     local acArr = CCArray:create()
        --     local callBackFun = CCCallFunc:create(callFun)
        --     local delayTime = CCDelayTime:create(0.5)
        --     acArr:addObject(delayTime)
        --     acArr:addObject(callBackFun)
        --     local seq = CCSequence:create(acArr)
        --     self.bgLayer:runAction(seq)
        --     self.awardBtn:setEnabled(false)
        elseif idx==12 then
            --自动完成
            local function accFunc()
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.lighttower then
                        acLighttowerVoApi:updata(sData.data.lighttower)
                        self:updateUI()

                        local diffGems = playerVoApi:getGems()-vo.tkInfo.gem
                        playerVoApi:setValue("gems",diffGems)
                    end
                end
                local function gotoPayHandler()
                    vipVoApi:showRechargeDialog(self.layerNum+1)
                end
                local function buyHandler()
                    socketHelper:getLighttowerUsegem(vo.tkInfo.id,realSwitchSubTab)
                end
                if playerVoApi:getGems() < vo.tkInfo.gem then
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoPayHandler,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+1,nil,nil,gotoPayHandler,getlocal("confirm"),getlocal("activity_heartOfIron_goto"))
                else
                    buyHandler()
                end
            end
            -- smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callFun,getlocal("dialog_title_prompt"),getlocal("ac_lighttower_tab1_autoTips",{vo.tkInfo.gem}),nil,self.layerNum+1,nil,nil)

            local params = {}
            params.content = getlocal("ac_lighttower_tab1_autoTips",{vo.tkInfo.gem})
            params.name = "ac_lightTower_tips1"
            if G_checkNeedPrompt(params.name)==true then
                local function confirmFunc()
                    accFunc()
                end
                G_showDailyPromptSmallDialog(self.layerNum+1,params,confirmFunc)
            else
                accFunc()
            end
        elseif idx==13 then
            --去完成
            G_goToDialog(vo.tkInfo.ty,self.layerNum+1,true)
        elseif idx==14 then
            local function callFun()
                --领取任务奖励
                local function realSwitchSubTab(fn,data)
                    self.gotoBtn2:setEnabled(true)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.lighttower then
                        acLighttowerVoApi:updata(sData.data.lighttower)
                        self:updateUI()
                        local award = FormatItem(sData.data.reward,true)
                        G_showRewardTip(award,true)
                        for k,v in pairs(award) do
                            G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num),nil,true)
                        end
                    else
                        self.gotoBtn2:setEnabled(true)
                    end
                end
                socketHelper:getLighttowerTaskreward(vo.tkInfo.id, realSwitchSubTab)
            end
            local acArr = CCArray:create()
            local callBackFun = CCCallFunc:create(callFun)
            local delayTime = CCDelayTime:create(0.5)
            acArr:addObject(delayTime)
            acArr:addObject(callBackFun)
            local seq = CCSequence:create(acArr)
            self.bgLayer:runAction(seq)

            self:playFlyEff()
            self.gotoBtn2:setEnabled(false)
        end
        
    end

    local autoBtn, m1, l1 = G_addBtn(botBg, self.layerNum, ccp(G_getW(botBg)/2-143, btnY), getlocal("ac_lighttower_tab1_btn1"), "acLighttower_btn1.png", "acLighttower_btn1.png", showAward, {anchorCcp=ccp(0.5, 0.5), childNum=5, touchNum=3, tag=12})
    l1:setPositionY(32)
    self.autoBtn=autoBtn

    local costLb=G_addLb(autoBtn, ccp(G_getW(autoBtn)/2+10, G_getH(autoBtn)+15), 100, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
    self.costLb=costLb
    local gemsSp = G_addSp(autoBtn, ccp(G_getW(autoBtn)/2, costLb:getPositionY()), "IconGold.png", {anchorCcp=ccp(1, 0.5), childNum=1, noTouch=true})

    local gotoBtn, m2, l2 = G_addBtn(botBg, self.layerNum, ccp(G_getW(botBg)/2+143, btnY), getlocal("ac_lighttower_tab1_btn2"), "acLighttower_btn2.png", "acLighttower_btn2.png", showAward, {anchorCcp=ccp(0.5, 0.5), childNum=5, touchNum=3, tag=13})
    l2:setPositionY(32)
    self.gotoBtn=gotoBtn

    local gotoBtn2, m3, l3 = G_addBtn(botBg, self.layerNum, ccp(G_getW(botBg)/2+143, btnY), getlocal("daily_scene_get"), "acLighttower_btn2.png", "acLighttower_btn2.png", showAward, {anchorCcp=ccp(0.5, 0.5), childNum=5, touchNum=3, tag=14})
    l3:setPositionY(32)
    self.gotoBtn2=gotoBtn2

    -- local awardBtn, btnMenu, btnLb = G_addBtn(botBg, self.layerNum, ccp(G_getW(botBg)/2, 283), getlocal("ac_lighttower_tab1_btn3"), "acLighttower_btn3.png", "acLighttower_btn3.png", showAward, {anchorCcp=ccp(0.5, 0.5), childNum=5, touchNum=3, tag=11})
    -- btnLb:setColor(ccc3(163, 95, 15))
    -- self.awardBtn=awardBtn

    local showAwardBtn, m4, l4 = G_addBtn(botBg, self.layerNum, ccp(G_getW(botBg)-55, 310), getlocal("ac_lighttower_tab1_btn3"), "acLighttower_gift.png", "acLighttower_gift.png", showAward, {anchorCcp=ccp(0.5, 0.5), childNum=5, fsize=G_getLS(20,16), touchNum=3, tag=10})
    l4:setAnchorPoint(ccp(0.5, 1))
    l4:setPositionY(5)
    l4:setColor(ccc3(255, 255, 180))
    self.showAwardBtn = showAwardBtn
end

function acLighttowerTab1New:playFlyEff()
    local curPos,endPos=self:getFlyPos()
    local dengStr=self:getDengStr()
    local flySp = CCSprite:createWithSpriteFrameName(dengStr)
    flySp:setAnchorPoint(ccp(0,0))
    flySp:setScale(0.7)
    flySp:setPosition(ccp(curPos.x,curPos.y))
    self.bgLayer:addChild(flySp,10)

    local function callFun()
        if flySp then
            flySp:stopAllActions()
            flySp:removeFromParentAndCleanup(true)
            flySp=nil
        end
    end
    local acCallFunc = CCCallFunc:create(callFun)
    local moveTo=CCMoveTo:create(0.5,endPos)
    local scaleToSmall = CCScaleTo:create(0.5,0.2)
    local acArr=CCArray:create()
    acArr:addObject(moveTo)
    acArr:addObject(acCallFunc)
    local seq=CCSequence:create(acArr)
    flySp:runAction(seq)

    local acArr2=CCArray:create()
    acArr2:addObject(scaleToSmall)
    local seq2=CCSequence:create(acArr2)
    flySp:runAction(seq2)
end

function acLighttowerTab1New:getFlyPos()
    local vo=acLighttowerVoApi:getAcVo()
    local type=vo.tkInfo.l or 1
    local targetPos=self.boxPosTb[type]
    local endx=targetPos.x
    local endy=targetPos.y
    local targetStartPos=ccp(self.flyPosSp:getPositionX()+13,self.flyPosSp:getPositionY()+153)
    local targetEndPos=ccp(endx,endy)
    return targetStartPos,targetEndPos
end

function acLighttowerTab1New:updateUI()
    local vo = acLighttowerVoApi:getAcVo()
    local allServerRewardTb=vo.allReward
    local allLen=SizeOfTable(allServerRewardTb)
    local pRewarTb=vo.specialReward

    self:initTop()
    if vo.allServerNum>=vo.totalAtt and vo.taInfoTb[allLen+1]==0 and vo.perNum>=vo.specialReward[1][1] then
        -- self.awardBtn:setEnabled(true)
        G_addRedPointSp(self.showAwardBtn, ccp(G_getW(self.showAwardBtn)-12,G_getH(self.showAwardBtn)-10))
    else
        -- self.awardBtn:setEnabled(false)
        G_removeRedPointSp(self.showAwardBtn)
    end

    if vo.allServerNum>vo.totalAtt then
        vo.allServerNum=vo.totalAtt
    end
    self.priLb:setString(getlocal("ac_lighttower_tab1_persion",{vo.perNum}))
    self.allLb:setString(getlocal("ac_lighttower_tab1_allServer",{vo.allServerNum,vo.totalAtt}))
    self.costLb:setString(vo.tkInfo.gem)

    if self.taskBkg then
        self.taskBkg:removeFromParentAndCleanup(true)
        self.taskBkg=nil
    end
    local size=25
    if G_isLongLanguage() then
        size=20
    end
    local tkData=vo.changedTask[vo.tkInfo.id]
    local taskBkg = G_addSp(self.bgLayer, ccp(G_SW/2, 70), "acLighttower_botBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=3, noTouch=true})
    self.taskBkg=taskBkg

    local titleStr=getlocal("activity_chunjiepansheng_" .. tkData.key .. "_title",{vo.tkInfo.cu,vo.tkInfo.con})
    local taskLb=G_addWrapLb(taskBkg, ccp(G_getW(taskBkg)/2,G_getH(taskBkg)-37),titleStr,G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType = "center",childNum = 1})
    G_addScale9Sp(taskLb, getCenterPoint(taskLb), "acLighttower_txtBg.png", CCRect(129, 15, 1, 1), CCSizeMake(G_getW(taskLb)+20, 28), {anchorCcp = ccp(0.5, 0.5), childNum=-1})

    local taskReward=FormatItem(tkData.reward[vo.tkInfo.l])
    local jifen=tkData.attribute[vo.tkInfo.l]
    local ink=0
    local iconSize, space = 80, 30
    local rNum = #taskReward
    if jifen and jifen > 0 then
        rNum = rNum + 1
    end
    local iconBeginX = (G_getW(taskBkg)-iconSize*rNum-(rNum-1)*space)/2 + iconSize/2
    for k,v in pairs(taskReward) do
        local icon,iconScale=G_getItemIcon(v,100,true,self.layerNum,function()end)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(iconBeginX+(k-1)*(iconSize+space), 153)
        icon:setScale(0.8)
        taskBkg:addChild(icon)
        local numLb=GetTTFLabel("x"..FormatNumber(v.num),25/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)
        ink=k
    end

    if jifen and jifen>0 then
        local dengStr=self:getDengStr()
        local icon=CCSprite:createWithSpriteFrameName(dengStr)
        icon:setScale(iconSize/G_getW(icon))
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(iconBeginX+ink*(iconSize+space),153)
        self.flyPosSp=icon
        taskBkg:addChild(icon)
        local numLb=GetTTFLabel("x"..jifen,25)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)
    end

    --0任务未完成 1可领取
    if vo.tkInfo.r==0 then
        self.autoBtn:setEnabled(true)
        self.gotoBtn:setEnabled(true)
        self.gotoBtn:setVisible(true)
        self.gotoBtn2:setVisible(false)
    elseif vo.tkInfo.r==1 then
        self.autoBtn:setEnabled(false)
        self.gotoBtn:setEnabled(true)
        self.gotoBtn:setVisible(false)
        self.gotoBtn2:setVisible(true)
    else
        self.autoBtn:setEnabled(false)
        self.gotoBtn:setEnabled(false)
        self.gotoBtn:setVisible(true)
        self.gotoBtn2:setVisible(false)
    end
end

function acLighttowerTab1New:getDengStr()
    local vo=acLighttowerVoApi:getAcVo()
    local type=vo.tkInfo.l or 1
    local dengStr="acLighttower_deng_"..type..".png"
    return dengStr
end

function acLighttowerTab1New:dispose()
    -- self:removeSmokeParticles()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end