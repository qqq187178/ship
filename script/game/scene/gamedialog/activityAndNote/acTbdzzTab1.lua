-- 探宝大作战第一页 抽奖
acTbdzzTab1={}

function acTbdzzTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	
    self.bgLayer=nil
    self.playBtnBg=nil
    self.playBtn=nil
    self.rewardIconList={}
    self.halo=nil           --赌博机的光圈
    self.tickIndex=nil
    self.tickInterval=5     --光圈移动的倒计时
    self.tickConst=5        --tick的间距
    self.haloPos=1          --光圈当前在第几个图标上
    self.layerNum=nil
    self.acTbdzzDialog=nil
    self.rewardList={}
    self.reward=nil
    self.rewardTenTb={}  --十连抽的奖励tb
    self.endIdxTb={} -- 十连抽的奖励位置
    self.touchEnabledSp=nil
    self.cellHeight=nil

    self.haloPos=0
    self.slowStart=false
    self.endIdx=0
    self.count=0
    self.endFlag=nil -- 动画结束的标志

    self.tenPlayFlag=nil

    return nc
end

function acTbdzzTab1:init(layerNum,acTbdzzDialog)
    self.layerNum=layerNum
    self.acTbdzzDialog=acTbdzzDialog
    self.bgLayer=CCLayer:create()
    self.v3BkgaddH = 0
    self.v3IconaddH = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        self:initDescLong()
    else
        self:initDescShort()
    end
    self:initRoulette()
    self:refresh()
    return self.bgLayer
end

function acTbdzzTab1:initDescLong()
    local vo = acTbdzzVoApi:getAcVo()
	-- 顶上的banner
	local bkg = G_addSp_noPlist(self.bgLayer, "public/acTbtzz/ac_tbdzzBanner_tab1.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-155), {anchorCcp=ccp(0.5,1), childNum=5, touchNum=4, layerNum=self.layerNum})
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height
    self.bkgW = bkgW
    self.bkgH = bkgH
    self.titleBg = bkg
    self.titleBgPosY = self.titleBg:getPositionY()
    -- 活动时间
    local timeLbPosY = bkgH - 10
    local fontSize = G_getLS(20,18)
    local timebg = G_addScale9Sp(bkg, ccp(bkgW/2, bkgH), "ac_zcrwTimeBg.png", CCRect(50,10,1,1), CCSizeMake(bkgW - 120, 25), {anchorCcp=ccp(0.5,1), childNum=2})
    local timeLb = G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, timebg:getContentSize().height/2), getlocal("activity_timeLabel").." "..acTbdzzVoApi:getTimeStr(), fontSize, timebg:getContentSize().width - 10, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    
    -- i
    local infoStr = "ac_tbdzz_tab1_info"
    if vo.appear and vo.appear ~= 1 then
        infoStr = "ac_tbdzz_tab1_v"..vo.appear.."_info"
    end
    local paramTb = nil
    if base.harmonyversion == 1 and vo.appear == 1 then
        local rewardData = G_getShenHeAward("default")
        local reward = FormatItem(rewardData)[1]
        paramTb = {{reward.name}}
        infoStr = "sh_ac_tbdzz_tab1_info"
    elseif base.harmonyversion == 1 and vo.appear == 3 then
        local rewardData = G_getShenHeAward("default")
        local reward = FormatItem(rewardData)[1]
        paramTb = {{reward.name}}
        infoStr = "sh_ac_tbdzz_tab1_v3_info"
    end
    G_addInfoBtn(bkg, self.layerNum, ccp(bkgW-10, timeLbPosY), 1, infoStr, {childNum=5,anchorCcp=ccp(1, 1),paramTb=paramTb})
    if vo.appear and vo.appear == 3 then --针对v3界面进行调整
        self.v3BkgaddH = bkgH --v3背景图用Y坐标调整量
        self.v3IconaddH = bkgH - 80 --v3图标用Y坐标调整量
        bkg:setOpacity(0)
        timebg:setOpacity(0)
        timeLb:setVisible(false)

        local timeLbPosX = bkgW/2
        local timeLbPosY = bkgH - 10
        local fontSize = G_getLS(20,18)
        local time =GetTTFLabelWrap(getlocal("activity_timeLabel"),fontSize,CCSizeMake(bkgW - 320,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        time:setAnchorPoint(ccp(0.5, 1))
        time:setPosition(ccp(timeLbPosX, timeLbPosY))
        bkg:addChild(time,5)

        local timeLbV3=GetTTFLabelWrap(acTbdzzVoApi:getTimeStr(),fontSize,CCSizeMake(bkgW - 320,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        timeLbV3:setAnchorPoint(ccp(0.5, 1))
        timeLbV3:setPosition(ccp(timeLbPosX, timeLbPosY - time:getContentSize().height - 5))
        bkg:addChild(timeLbV3,5)
    end
end  

function acTbdzzTab1:initDescShort()
    local vo = acTbdzzVoApi:getAcVo()
    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(46, 39, 1, 1),function()end)
    bkg:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    bkg:setAnchorPoint(ccp(0,1))
    bkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, 70))
    bkg:setPosition(ccp(20, G_VisibleSizeHeight-160))

    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height
    self.bkgW = bkgW
    self.bkgH = bkgH
    self.bgLayer:addChild(bkg)
    
    self.titleBg = bkg
    self.titleBgPosY = self.titleBg:getPositionY()

    -- 活动时间
    local timeLbPosX = bkgW/2
    local timeLbPosY = bkgH - 10
    local fontSize = G_getLS(20,18)
    local time =GetTTFLabelWrap(getlocal("activity_timeLabel"),fontSize,CCSizeMake(bkgW - 320,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    time:setAnchorPoint(ccp(0.5, 1))
    time:setPosition(ccp(timeLbPosX, timeLbPosY))
    bkg:addChild(time)

    local timeLb=GetTTFLabelWrap(acTbdzzVoApi:getTimeStr(),fontSize,CCSizeMake(bkgW - 320,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    timeLb:setAnchorPoint(ccp(0.5, 1))
    timeLb:setPosition(ccp(timeLbPosX, timeLbPosY - time:getContentSize().height - 5))
    bkg:addChild(timeLb)

    -- i
    local infoStr = "ac_tbdzz_tab1_info"
    if vo.appear and vo.appear ~= 1 then
        infoStr = "ac_tbdzz_tab1_v"..vo.appear.."_info"
    end
    local paramTb = nil
    if base.harmonyversion == 1 and vo.appear == 1 then
        local rewardData = G_getShenHeAward("default")
        local reward = FormatItem(rewardData)[1]
        paramTb = {{reward.name}}
        infoStr = "sh_ac_tbdzz_tab1_info"
    elseif base.harmonyversion == 1 and vo.appear == 3 then
        local rewardData = G_getShenHeAward("default")
        local reward = FormatItem(rewardData)[1]
        paramTb = {{reward.name}}
        infoStr = "sh_ac_tbdzz_tab1_v3_info1"
    end
    G_addInfoBtn(bkg, self.layerNum, ccp(bkgW-10, timeLbPosY), 1, infoStr, {childNum=1,anchorCcp=ccp(1, 1),paramTb=paramTb})
end

-- 抽奖主体
function acTbdzzTab1:initRoulette()
    local vo = acTbdzzVoApi:getAcVo()
    -- 最下面那个地图背景
    local bkgStr = "ac_tbdzzBkg.jpg"
    if vo.appear and vo.appear ~= 1 then
        bkgStr = "ac_tbdzzBkg_v"..vo.appear..".jpg"
    end

    local contentBkg = G_addSp_noPlist(self.bgLayer, "public/acTbtzz/"..bkgStr, ccp(G_VisibleSizeWidth*0.5,self.titleBgPosY - self.bkgH + self.v3BkgaddH), {anchorCcp=ccp(0.5,1), childNum=1, touchNum=4, layerNum=self.layerNum})
    contentBkg:setScaleX((G_VisibleSizeWidth - 40)/contentBkg:getContentSize().width)
    contentBkg:setScaleY((self.titleBgPosY - self.bkgH - 25 + self.v3BkgaddH)/contentBkg:getContentSize().height)


    local acTbdzzCfg=vo.acCfg
    local rewardData=acTbdzzCfg
    local rewardPool=FormatItem(rewardData.pool1,nil,true) or {}
    local iconWidth = math.floor((G_VisibleSize.width - 40)/5)
    local iconHeight=iconWidth
    local fontSize = G_getLS(20,18)

    local btnBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    btnBg:setContentSize(CCSizeMake((iconWidth)*3, self.titleBgPosY - self.bkgH - iconHeight * 2 - 25))
    btnBg:setAnchorPoint(ccp(0.5,0))
    btnBg:setPosition(ccp(G_VisibleSize.width/2, 25 + iconHeight))
    btnBg:setTouchPriority(0)
    btnBg:setOpacity(0)
    self.bgLayer:addChild(btnBg,2)
    self.playBtnBg=btnBg

    local btnBgW = btnBg:getContentSize().width
    local btnBgH = btnBg:getContentSize().height

    local function touch() -- 结束奖励动画的播放直接展示奖励
        self.endFlag = true
    end
    self.touchEnabledSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),touch)
    self.touchEnabledSp:setAnchorPoint(ccp(0,0))
    self.touchEnabledSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.touchEnabledSp:setIsSallow(true)
    self.touchEnabledSp:setTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.touchEnabledSp,self.layerNum)
    self.touchEnabledSp:setOpacity(0)
    self.touchEnabledSp:setPosition(ccp(10000,0))
    self.touchEnabledSp:setVisible(false)

    self.itemCfg = FormatItem(vo.acCfg.needProp)[1]  -- 道具配置
    local itemCount = bagVoApi:getItemNumId(self.itemCfg.id)

    -- 道具图标
    self.itemIcon = CCSprite:createWithSpriteFrameName(self.itemCfg.pic)
    self.itemIcon:setAnchorPoint(ccp(0, 0.5))
    self.itemIcon:setPosition(ccp(10, btnBgH-40 + self.v3IconaddH))
    self.itemIcon:setScale(0.5)
    btnBg:addChild(self.itemIcon)
    -- 数量标签
    local itemLb=GetTTFLabelWrap("x"..itemCount, fontSize,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    itemLb:setAnchorPoint(ccp(0, 0.5))
    itemLb:setPosition(ccp(55, btnBgH-40 + self.v3IconaddH))
    self.itemCountLb = itemLb
    btnBg:addChild(self.itemCountLb)

    if itemCount <= 0 then
        self.itemCountLb:setColor(G_ColorRed)
    else
        self.itemCountLb:setColor(G_ColorWhite)
    end


    -- log按钮
    local function getHistory()
        local function requestCallback(reportData)
			local record={}
			if reportData then
				for k,v in pairs(reportData) do
					local reward={}
					if v[3] then
						reward = FormatItem(v[3])
					end
					if v[4] and SizeOfTable(v[4])>0 then
                        table.insert(reward, FormatItem(v[4][1])[1])
                    end
                    local desc = getlocal("ac_tbdzz_btnLb1", {v[2]})
                    if vo.appear and vo.appear ~= 1 then
                        desc = getlocal("ac_tbdzz_btnLb1_v"..vo.appear, {v[2]})
                    end
                    if base.harmonyversion == 1 and vo.appear == 3 then
                        desc = getlocal("ac_zysc_btnLb", {v[2]}) 
                    end
					local colorTb={nil,G_ColorYellowPro,nil}
					table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
				end
			end
			local function sortFunc(a,b)
				if a and b and a.time and b.time then
					return tonumber(a.time)>tonumber(b.time)
				end
			end
			table.sort(record,sortFunc)
			local recordCount=SizeOfTable(record)
			if recordCount==0 then
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
				do return end
            end
			local function confirmHandler()
            end
			require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("ac_Gqlh_log"),record,false,self.layerNum+2,confirmHandler,true,10)
        end
        acTbdzzVoApi:getLog(requestCallback)
    end
    G_addBtn(btnBg, self.layerNum+1, ccp(btnBgW-20,btnBgH-20 + self.v3IconaddH), "", "minister_history.png", "minister_history.png", getHistory, {touchNum=5, anchorCcp=ccp(1, 1)})

    -- 按钮下面的一行描述
    local descLb=GetTTFLabelWrap("",fontSize,CCSizeMake(btnBgW - 40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    descLb:setAnchorPoint(ccp(0.5, 0))
    descLb:setPosition(ccp(btnBgW/2, 10 + self.v3IconaddH))
    btnBg:addChild(descLb, 2)

    if base.harmonyversion == 1 and vo.appear == 1 then -- 第二个appear是德国的，不需要审核版
        local rewardData = G_getShenHeAward("default")
        local reward = FormatItem(rewardData)[1]
        descLb:setString(getlocal("ac_tbdzz_lb1", {reward.name}))
    elseif base.harmonyversion == 1 and vo.appear == 3 then
        local rewardData = G_getShenHeAward("default")
        local reward = FormatItem(rewardData)[1]
        descLb:setString(getlocal("sh_ac_tbdzz_v3_lb1", {reward.name}))
    end
    local itemNum = acTbdzzVoApi:getItemNum()

    local btnPosY = descLb:getPositionY() + descLb:getContentSize().height + 10 + self.v3IconaddH/8
    local function onPlay()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        
        local itemNum = acTbdzzVoApi:getItemNum()
        if itemNum >= self.itemCfg.num or playerVoApi:getGems() >= vo.acCfg.cost then
            -- 单抽回调
            local function lotteryCallback(rewardData, hReward)
                self.touchEnabledSp:setVisible(true)
                self.touchEnabledSp:setPosition(ccp(0,0))
                if self.acTbdzzDialog then
                    self.acTbdzzDialog.canClickTab=false
                end
                if itemNum < self.itemCfg.num then
                    playerVoApi:setGems(playerVoApi:getGems()-vo.acCfg.cost)
                else
                    local propID=(tonumber(self.itemCfg.key) or tonumber(RemoveFirstChar(self.itemCfg.key)))
                    bagVoApi:useItemNumId(propID, self.itemCfg.num)
                end

                if self and self.bgLayer then
                    self:refresh()
                    self.playBtn:setEnabled(false)
                    self.playTenBtn:setEnabled(false)

                    self.reward=FormatItem(rewardData[1]) or {}
                    for k,v in pairs(self.reward) do
                        if v.type=="h" then
                            heroVoApi:addSoul(v.key,v.num)
                        end
                        G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),nil,true)
                    end
                    self:play()
                end
            end
            
            -- 单抽
            local function onConfirm()
                acTbdzzVoApi:tbdzzLottery(1,lotteryCallback)
            end

            if itemNum < self.itemCfg.num then
                local str = getlocal("ac_tbdzz_tip1", {vo.acCfg.cost})
                if vo.appear and vo.appear == 2 then
                    str = getlocal("ac_tbdzz_tip1_v2", {vo.acCfg.cost})
                end

                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),str,nil,self.layerNum+2)
            else
                onConfirm()
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noEnoughGold"),30)
        end
    end
    local textSize = G_getLS(20,15)

    -- 抽奖按钮
    local btnStr1 = getlocal("ac_tbdzz_btnLb1", {1})
    local btn1Pic = "acNszb_btn.png"
    local btn1PicDown = "acNszb_btnDown.png"
    if vo.appear and vo.appear ~= 1 then
        btnStr1 = getlocal("ac_tbdzz_btnLb1_v"..vo.appear, {1}) 
    end
    if vo.appear and vo.appear == 199 then--按钮样式暂时不变
        btn1Pic = "BtnRechargeSmall.png"
        btn1PicDown = "BtnRechargeSmall_Down.png"
    end
    if base.harmonyversion == 1 and vo.appear == 3 then
        btnStr1 = getlocal("ac_zysc_btnLb", {1}) 
    end
    self.playBtn = GetButtonItem(btn1Pic,btn1PicDown,btn1PicDown,onPlay,nil,btnStr1,textSize)
    self.playBtn:setAnchorPoint(ccp(0.5,0))
    local playBtnMenu=CCMenu:createWithItem(self.playBtn)
    playBtnMenu:setPosition(ccp(btnBg:getContentSize().width/2 - 100, btnPosY))
    playBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    btnBg:addChild(playBtnMenu,2)

    -- 钻石消耗节点
    local oneCostGemNode=CCNode:create()
    oneCostGemNode:setAnchorPoint(ccp(0.5,1))
    oneCostGemNode:setPosition(ccp(self.playBtn:getContentSize().width/2,self.playBtn:getContentSize().height))
    self.playBtn:addChild(oneCostGemNode)
    
    self.oneCostGemNode=oneCostGemNode

    local oneGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(0,0))
    oneGemsSp:setPosition(ccp(0, 0))
    oneCostGemNode:addChild(oneGemsSp)

    local oneCostGemLb=GetTTFLabel(vo.acCfg.cost,25)
    oneCostGemLb:setAnchorPoint(ccp(0,0))
    oneCostGemLb:setPosition(ccp(oneGemsSp:getContentSize().width, 0))
    oneCostGemNode:addChild(oneCostGemLb)
    self.oneCostGemLb=oneCostGemLb

    local lbWidth=oneCostGemLb:getContentSize().width+oneGemsSp:getContentSize().width + 10
    oneCostGemNode:setContentSize(CCSizeMake(lbWidth,1))

    self.oneCostGemNode:setVisible(false)
    
    --道具消耗节点
    local oneCostItemNode=CCNode:create()
    oneCostItemNode:setAnchorPoint(ccp(0.5,1))
    oneCostItemNode:setPosition(ccp(self.playBtn:getContentSize().width/2,self.playBtn:getContentSize().height))
    self.playBtn:addChild(oneCostItemNode)
    
    self.oneCostItemNode=oneCostItemNode

    local oneItemSp = CCSprite:createWithSpriteFrameName(self.itemCfg.pic)
    oneItemSp:setAnchorPoint(ccp(0,0))
    oneItemSp:setPosition(ccp(0, 0))
    oneItemSp:setScale(0.5)
    oneCostItemNode:addChild(oneItemSp)

    local oneCostItemLb=GetTTFLabel(self.itemCfg.num,25)
    oneCostItemLb:setAnchorPoint(ccp(0,0))
    oneCostItemLb:setPosition(ccp(oneItemSp:getContentSize().width*0.5,0))
    oneCostItemNode:addChild(oneCostItemLb)
    self.oneItemCostLb=oneCostItemLb

    local lbWidth1=oneCostItemLb:getContentSize().width+oneItemSp:getContentSize().width + 10
    oneCostItemNode:setContentSize(CCSizeMake(lbWidth1,1))

    self.oneCostItemNode:setVisible(false)

    if itemNum >= self.itemCfg.num then -- 道具够
        self.oneCostItemNode:setVisible(true)
        self.oneCostGemNode:setVisible(false)
    else  -- 道具不够
        self.oneCostItemNode:setVisible(false)
        self.oneCostGemNode:setVisible(true)
    end

    -- 十连抽
    local function onTenPlay()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        local itemNum = acTbdzzVoApi:getItemNum()
        if itemNum >= vo.acCfg.mulNums * self.itemCfg.num or playerVoApi:getGems() >= vo.acCfg.mulCost then
            -- 十连抽回调
            local function lotteryCallback(rewardData, hReward)

                self.touchEnabledSp:setVisible(true)
                self.touchEnabledSp:setPosition(ccp(0,0))

                if itemNum < vo.acCfg.mulNums * self.itemCfg.num then
                    playerVoApi:setGems(playerVoApi:getGems()-vo.acCfg.mulCost)
                else
                    local propID=(tonumber(self.itemCfg.key) or tonumber(RemoveFirstChar(self.itemCfg.key)))
                    bagVoApi:useItemNumId(propID, vo.acCfg.mulNums)
                end
                self:refresh()

                self.tenPlayFlag = true
                if self and self.bgLayer then
                    local content={}
                    local msgContent={}
                    for i = 1, #rewardData do
                        local award=FormatItem(rewardData[i],nil,true)[1]
                        table.insert(content,{award=award})
                        local color = G_ColorWhite
                        local showStr = getlocal("congratulationsGet",{award.name .. "*" .. FormatNumber(award.num)})
                        table.insert(msgContent,{showStr,color})
                        if award.type=="h" then
                            heroVoApi:addSoul(award.key,award.num)
                        end
                        G_addPlayerAward(award.type,award.key,award.id,award.num,nil,true)
                        table.insert(self.rewardTenTb, award)
                    end
                    if base.harmonyversion == 1 and hReward then
                        local rd = FormatItem(hReward[1])[1]
                        table.insert(content,{award=rd})
                        local color = G_ColorWhite
                        local showStr = getlocal("congratulationsGet",{rd.name .. "*" .. FormatNumber(rd.num)})
                        table.insert(msgContent,{showStr,color})
                        G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                    end

                    -- 奖励面板展示
                    local function showRewards()
                        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"    
                        local titleStr=getlocal("ac_tbdzz_lb5")
                        if vo.appear and vo.appear == 2 then
                            titleStr = getlocal("ac_tbdzz_lb5_v2")
                        end
                        local function confirmHandler()
                        end
                        acMingjiangpeiyangSmallDialog:showSearchRewardsDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0,0,400,350),CCRect(130,50,1,1),titleStr,content,nil,true,self.layerNum+2,confirmHandler,true,true,nil,nil,nil,msgContent)
                        self.lotteryCallBack=nil
                    end
                    self.lotteryCallBack=showRewards

                    self:tenPlay()
                end
            end
            -- 十连抽
            local function onConfirm()
                acTbdzzVoApi:tbdzzLottery(vo.acCfg.mulNums,lotteryCallback)
            end
            if itemNum < vo.acCfg.mulNums * self.itemCfg.num then
                local str = getlocal("ac_tbdzz_tip1", {vo.acCfg.mulCost})
                if vo.appear and vo.appear == 2 then
                    str = getlocal("ac_tbdzz_tip1_v2", {vo.acCfg.mulCost})
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),str,nil,self.layerNum+2)
            else
                onConfirm()
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noEnoughGold"),30)
        end
    end

    -- 十连抽按钮
    local btnStr2 = getlocal("ac_tbdzz_btnLb1", {vo.acCfg.mulNums})
    local mulBtnPic = "dailyTask3_btn.png"
    local mulBtnPicDown = "dailyTask3_btnDown.png"
    if vo.appear and vo.appear ~= 1 then
        btnStr2 = getlocal("ac_tbdzz_btnLb1_v"..vo.appear, {vo.acCfg.mulNums})
    end
    if vo.appear and vo.appear == 199 then--按钮样式暂时不变
        mulBtnPic = "BtnCancleSmall.png"
        mulBtnPicDown = "BtnCancleSmall_Down.png"
    end
    if base.harmonyversion == 1 and vo.appear == 3 then
        btnStr2 = getlocal("ac_zysc_btnLb", {vo.acCfg.mulNums}) 
    end
    self.playTenBtn = GetButtonItem(mulBtnPic,mulBtnPicDown,mulBtnPicDown,onTenPlay,nil,btnStr2,textSize)
    self.playTenBtn:setAnchorPoint(ccp(0.5,0))
    local playTenBtnMenu=CCMenu:createWithItem(self.playTenBtn)
    playTenBtnMenu:setPosition(ccp(btnBg:getContentSize().width/2 + 100, btnPosY))
    playTenBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    btnBg:addChild(playTenBtnMenu,2)

    -- 文字以及道具图标
    -- 钻石消耗节点
    local tenCostGemNode=CCNode:create()
    tenCostGemNode:setAnchorPoint(ccp(0.5,1))
    tenCostGemNode:setPosition(ccp(self.playTenBtn:getContentSize().width/2,self.playTenBtn:getContentSize().height))
    self.playTenBtn:addChild(tenCostGemNode)
    
    self.tenCostGemNode=tenCostGemNode
    local tenGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(0,0))
    tenGemsSp:setPosition(ccp(0, 0))
    tenCostGemNode:addChild(tenGemsSp)

    local tenCostGemLb=GetTTFLabel(vo.acCfg.mulCost,25)
    tenCostGemLb:setAnchorPoint(ccp(0,0))
    tenCostGemLb:setPosition(ccp(tenGemsSp:getContentSize().width, 0))
    tenCostGemNode:addChild(tenCostGemLb)
    self.tenCostGemLb=tenCostGemLb
    local lbWidth2=tenCostGemLb:getContentSize().width+tenGemsSp:getContentSize().width
    tenCostGemNode:setContentSize(CCSizeMake(lbWidth2,1))

    self.tenCostGemNode:setVisible(false)
    
    --道具消耗节点
    local tenCostItemNode=CCNode:create()
    tenCostItemNode:setAnchorPoint(ccp(0.5,1))
    tenCostItemNode:setPosition(ccp(self.playTenBtn:getContentSize().width/2,self.playTenBtn:getContentSize().height))
    self.playTenBtn:addChild(tenCostItemNode)
    
    self.tenCostItemNode=tenCostItemNode

    local tenItemSp = CCSprite:createWithSpriteFrameName(self.itemCfg.pic)
    tenItemSp:setAnchorPoint(ccp(0,0))
    tenItemSp:setPosition(ccp(0, 0))
    tenItemSp:setScale(0.5)
    tenCostItemNode:addChild(tenItemSp)

    local tenCostItemLb=GetTTFLabel(vo.acCfg.mulNums,25)
    tenCostItemLb:setAnchorPoint(ccp(0,0))
    tenCostItemLb:setPosition(ccp(tenItemSp:getContentSize().width*0.5,0))
    tenCostItemNode:addChild(tenCostItemLb)
    self.tenCostItemLb=tenCostItemLb

    local lbWidth3=tenCostItemLb:getContentSize().width+tenItemSp:getContentSize().width + 10
    tenCostItemNode:setContentSize(CCSizeMake(lbWidth3,1))

    self.tenCostItemNode:setVisible(false)

    if itemNum >= vo.acCfg.mulNums * self.itemCfg.num then -- 道具够
        self.tenCostItemNode:setVisible(true)
        self.tenCostGemNode:setVisible(false)
    else  -- 道具不够
        self.tenCostItemNode:setVisible(false)
        self.tenCostGemNode:setVisible(true)
    end

    -- 奖池的奖励图标    
    local iconBg1Width = 130 -- 深黄色图标背景的宽度
    local iconBg2Width = 116 -- 浅黄色图标背景的宽度
    local bgRealWidth = math.min(iconBg1Width, (G_VisibleSizeWidth - 40 - iconBg1Width * 2)/3)
    local bgRealHeight = math.min(iconBg1Width, (self.titleBgPosY - self.bkgH - 25 - iconBg1Width * 2)/4)

    local iconPosX = 20
    for k,v in pairs(rewardPool) do
        local i=k
        if v then
            -- 道具图标下面的背景
            local itemIconBgStr = "ac_tbdzz_itemBg1.png"
            if i == 1 or i == 5 or i == 10 or i == 14 then -- 四个角
                itemIconBgStr = "ac_tbdzz_itemBg2.png"
            end
            if vo.appear and vo.appear ~= 1 then -- 啤酒节版本,v3
                itemIconBgStr = "ac_tbdzz_itemBg1_v"..vo.appear..".png"
                if i == 1 or i == 5 or i == 10 or i == 14 then -- 四个角
                    itemIconBgStr = "ac_tbdzz_itemBg2_v"..vo.appear..".png"
                end
            end
            local bgSp = G_addSp(self.bgLayer, ccp(0, 0), itemIconBgStr, {anchorCcp=ccp(0.5, 0.5), childNum=2})

            if i == 1 then
                bgSp:setPosition(ccp(iconPosX + iconBg1Width/2, self.titleBgPosY - self.bkgH - iconBg1Width/2 + self.v3IconaddH))
            elseif i == 14 then
                bgSp:setPosition(ccp(iconPosX + iconBg1Width/2, 25 + iconBg1Width/2 + self.v3IconaddH))
            elseif i == 5 then
                bgSp:setPosition(ccp(G_VisibleSizeWidth - 20 - iconBg1Width/2, self.titleBgPosY - self.bkgH - iconBg1Width/2 + self.v3IconaddH))
            elseif i == 10 then
                bgSp:setPosition(ccp(G_VisibleSizeWidth - 20 - iconBg1Width/2, 25 + iconBg1Width/2 + self.v3IconaddH))
            elseif i >= 2 and i < 5 then -- 第一行中间的三个
                bgSp:setPosition(ccp(iconPosX + iconBg1Width + bgRealWidth/2 + (i - 2) * bgRealWidth, self.titleBgPosY - self.bkgH - iconBg1Width/2 + self.v3IconaddH))
                bgSp:setScale(bgRealWidth/iconBg2Width)
            elseif i >= 6 and i < 10 then -- 右侧中间的四个
                bgSp:setPosition(ccp(G_VisibleSizeWidth - 20 - iconBg1Width/2, self.titleBgPosY - self.bkgH - iconBg1Width - bgRealHeight/2 - (i - 6) * bgRealHeight + self.v3IconaddH))
                bgSp:setScale(bgRealHeight/iconBg2Width)
            elseif i >= 11 and i < 14 then -- 下边的中间三个
                bgSp:setPosition(ccp(G_VisibleSizeWidth - 20 - iconBg1Width - bgRealWidth/2 - (i - 11) * bgRealWidth, 25 + iconBg1Width/2 + self.v3IconaddH))
                bgSp:setScale(bgRealWidth/iconBg2Width)
            elseif i >= 15 and i <= 18 then -- 左边中间的三个
                bgSp:setPosition(ccp(iconPosX + iconBg1Width/2, 25 + iconBg1Width + bgRealHeight/2 + (i - 15) * bgRealHeight + self.v3IconaddH))
                bgSp:setScale(bgRealHeight/iconBg2Width)
            end

            -- 道具图标
            local icon, iconScale
            if rewardPool[k].type == "h" and vo.appear and vo.appear == 3 then
                --
                local function iconTouch()
                    propInfoDialog:create(sceneGame,v,self.layerNum+3,nil,nil,nil,nil,nil,nil,true)
                    return false
                end   
                icon, iconScale = G_getItemIcon(rewardPool[k], 80, true, self.layerNum, iconTouch)
                icon:setTouchPriority(-(self.layerNum-1)*20-4)
                icon:setTag(123+i)
                icon:setAnchorPoint(ccp(0.5, 0.5))
                icon:setPosition(bgSp:getContentSize().width/2, bgSp:getContentSize().height/2)
                bgSp:addChild(icon, 1)
            else
                icon, iconScale = G_getItemIcon(rewardPool[k], 80, true, self.layerNum)
                icon:setIsSallow(false)
                icon:setTouchPriority(-(self.layerNum-1)*20-4)
                icon:setTag(123+i)
                icon:setAnchorPoint(ccp(0.5, 0.5))
                icon:setPosition(bgSp:getContentSize().width/2, bgSp:getContentSize().height/2)
                bgSp:addChild(icon, 1)
            end
            

            if rewardPool[k].isflash then
                local flashScale = 1.4
                if vo.appear and vo.appear == 3 then
                    flashScale = 2
                end
                G_addRectFlicker(icon,flashScale,flashScale)
            end
            
            local numLabel = GetTTFLabel("x"..FormatNumber(rewardPool[k].num), 20 / iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(icon:getContentSize().width - 10, 5)
            icon:addChild(numLabel, 1)

            if rewardPool[k].type == "p" then
                G_showPropDetail2(rewardPool[k].key,icon,nil,nil,self.layerNum,88,0,nil,-(self.layerNum-1)*20-5)
            end
            self.rewardIconList[i]=bgSp
            self.rewardList[i]=v
        end
    end
    local function nilFunc()
    end
    self.halo=LuaCCScale9Sprite:createWithSpriteFrameName("guide_res.png",CCRect(28,28,2,2),nilFunc)
    self.halo:setContentSize(CCSizeMake(100+8,100+8))
    self.halo:setAnchorPoint(ccp(0.5,0.5))
    self.halo:setTouchPriority(0)
    self.halo:setVisible(false)
    local tx,ty=self.rewardIconList[1]:getPosition()
    self.halo:setPosition(tx,ty)
    self.bgLayer:addChild(self.halo,3)
end

function acTbdzzTab1:play()
    self.tickIndex=0
    self.tickInterval=3
    self.tickConst=3
    self.intervalNum=3 --fasttick间隔 3帧一次

    self.haloPos=0
    self.slowStart=false
    
    self.endIdx=0
    for k,v in pairs(self.rewardList) do
        if self.rewardList and v and v.type==self.reward[1].type and v.key==self.reward[1].key and v.num==self.reward[1].num then
            self.endIdx=k
        end
    end
    self.slowTime=4
    if self.endIdx>0 then
        self.count=18*self.tickConst --转1圈之后开始减速
        if self.endIdx>self.slowTime then
            self.slowStartIndex=self.endIdx-self.slowTime
        else
            self.count=self.count-((self.slowTime-1)*self.tickConst)
            self.slowStartIndex=self.endIdx-self.slowTime+18
        end
    else
        self:refresh()
    end
end

function acTbdzzTab1:tenPlay()
    self.tickIndex=0
    self.tickInterval=2
    self.tickConst=2
    self.intervalNum=2 --fasttick间隔
    self.tenInterval=30 -- 转一圈之后和下一圈之间的间隔
    self.tenIntervalNum=30
    self.tenRoundFlag=1 -- 转一圈加一

    self.haloPos=0
    self.slowStart=false

    self.endIdx=0
    self.endIdxTb={} -- 记录十连抽每圈的结束点
    for i = 1, #self.rewardTenTb do
        for k,v in pairs(self.rewardList) do
            if self.rewardList and v and v.type==self.rewardTenTb[i].type and v.key==self.rewardTenTb[i].key and v.num==self.rewardTenTb[i].num then
                table.insert(self.endIdxTb, k)
                break
            end
        end
    end

    self.endIdx=self.endIdxTb[#self.endIdxTb]

    self.slowTime=4
    
    self.count=18*self.tickConst*9 + self.endIdx*self.tickConst
    self.slowStartIndex=-1

end

function acTbdzzTab1:fastTick()
    if self.endFlag == true then
        self.tickIndex =nil
        if self.tenPlayFlag == true then
            self:tenPlayEndEffect()
            self.tenPlayFlag = nil
        else
            self.haloPos=self.endIdx
            local tx,ty=self.rewardIconList[self.haloPos]:getPosition()
            self.halo:setPosition(tx,ty)
            self:playEndEffect()
        end
        self.endFlag = nil
        do return end
    end
    if self.tickIndex ~=nil then
        if self.tenPlayFlag == true then
            if self.tenRoundFlag <= #self.endIdxTb then -- 没转完十圈
                if self.tickIndex == (self.tenRoundFlag - 1) * 18 * self.tickConst + self.endIdxTb[self.tenRoundFlag] * self.tickConst and self.tenInterval > 0 then
                    self.tenInterval = self.tenInterval-1
                    if self.tenInterval == 0 then
                        self.tenRoundFlag = self.tenRoundFlag + 1
                        self.tenInterval = self.tenIntervalNum
                        self.tickIndex=self.tickIndex+1
                        self.tickInterval=self.tickInterval-1
                    end
                else
                    self.tickIndex=self.tickIndex+1
                    self.tickInterval=self.tickInterval-1
                end
            else
                self.endFlag = true
                do return end
            end
        else
            self.tickIndex=self.tickIndex+1
            self.tickInterval=self.tickInterval-1
        end
        if(self.tickInterval<=0)then
            self.tickInterval=self.tickConst
            self.haloPos=self.haloPos+1
            if(self.haloPos>18)then
                self.haloPos=self.haloPos%18
            end
            local tx,ty=self.rewardIconList[self.haloPos]:getPosition()
            self.halo:setPosition(tx,ty)
            if self.halo:isVisible()==false then
                self.halo:setVisible(true)
            end
            if (self.tickIndex>=self.count) then 
                if(self.haloPos==self.slowStartIndex)then
                    self.slowStart=true
                end
                if (self.slowStart) then
                    --此处执行减速逻辑,减到一定速度(60)之后就不再减
                    -- if(self.tickIndex>self.lastTs)then
                        if (self.tickConst<self.tickConst*3) then
                            self.tickConst=self.tickConst+self.tickConst
                        elseif self.tickConst<self.intervalNum*4 then
                            self.tickConst=self.tickConst+self.tickConst*2
                        end
                    -- end

                end
                if self.endIdx>0 and (self.haloPos==self.endIdx) and self.tickIndex~=self.count then
                    local function playEnd()
                        self.tickIndex =nil
                        if self.tenPlayFlag == true then
                            self:tenPlayEndEffect()
                            self.tenPlayFlag = nil
                        else
                            self:playEndEffect()
                        end
                    end
                    local delay=CCDelayTime:create(0.5)
                    local callFunc=CCCallFuncN:create(playEnd)
                    
                    local acArr=CCArray:create()
                    acArr:addObject(delay)
                    acArr:addObject(callFunc)
                    local seq=CCSequence:create(acArr)
                    self.bgLayer:runAction(seq) 
                end
            end
        end
    end
end

function  acTbdzzTab1:tenPlayEndEffect()
    self.rewardTenTb={}
    self.endIdxTb={}
    if self.touchEnabledSp then
        self.touchEnabledSp:setVisible(false)
        self.touchEnabledSp:setPosition(ccp(10000,0))
    end
    if self.halo then
        self.halo:setVisible(false)
    end
    if self.lotteryCallBack then
        self.lotteryCallBack()
    end
end

function  acTbdzzTab1:playEndEffect()--if vo.appear and vo.appear ~= 1 then   
    local vo = acTbdzzVoApi:getAcVo()

    local bgSize=self.rewardIconList[self.haloPos]:getContentSize()
    local item=self.rewardList[self.haloPos]
    
    self.rewardIconBg = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
    self.rewardIconBg:setAnchorPoint(ccp(0.5,0.5))
    local tx,ty=self.rewardIconList[self.haloPos]:getPosition()
    self.rewardIconBg:setPosition(tx,ty)


    local rewardIcon=self.rewardIconList[self.haloPos]:getChildByTag(123+self.haloPos)
    if item.key=="energy" then
        rewardIcon = GetBgIcon(item.pic)
    else
        -- rewardIcon = CCSprite:createWithSpriteFrameName(item.pic)
        rewardIcon=G_getItemIcon(item,100,true,self.layerNum)
    end
    rewardIcon:setAnchorPoint(ccp(0.5,0.5))
    rewardIcon:setPosition(ccp(self.rewardIconBg:getContentSize().width/2,self.rewardIconBg:getContentSize().height/2))
    self.rewardIconBg:addChild(rewardIcon)
    local tbItemChildNum = 4
    if vo.appear and vo.appear == 3 then   --单抽奖励展示的Icon
        tbItemChildNum = 6
    end
    self.bgLayer:addChild(self.rewardIconBg,tbItemChildNum)
    local scale=100/rewardIcon:getContentSize().width
    rewardIcon:setScale(scale)
    local maskSpHeight = G_VisibleSizeHeight - 155 - self.bkgH - 25
    local tbChildNum = 3
    if vo.appear and vo.appear == 3 then   --单抽奖励展示的蒙板
        maskSpHeight = G_VisibleSizeHeight
        tbChildNum = 5
    end
    if self.maskSp==nil then
        local function tmpFunc()
        end
        self.maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
        self.maskSp:setOpacity(255)
        local size=CCSizeMake(G_VisibleSize.width-40, maskSpHeight)
        self.maskSp:setContentSize(size)
        self.maskSp:setAnchorPoint(ccp(0.5, 0.5))
        self.maskSp:setPosition(ccp(G_VisibleSize.width/2, 25 + maskSpHeight/2))
        self.maskSp:setIsSallow(true)
        self.maskSp:setTouchPriority(-(self.layerNum-1)*20-8)
        self.bgLayer:addChild(self.maskSp,tbChildNum)
    else
        self.maskSp:setVisible(true)
        self.maskSp:setPosition(ccp(G_VisibleSize.width/2, 25 + maskSpHeight/2))
    end

    if self.confirmBtn==nil then
        local function hideMask()
            if self then
                self.rewardIconBg:removeFromParentAndCleanup(true)
                self.rewardIconBg=nil

                if self.maskSp then
                    self.maskSp:setPosition(ccp(10000,0))
                    self.maskSp:setVisible(false)
                end
                if self.confirmBtn then
                    self.confirmBtn:setEnabled(false)
                    self.confirmBtn:setVisible(false)
                end
                if self.halo then
                    self.halo:setVisible(false)
                end
                if self.nameLb then
                    self.nameLb:setVisible(false)
                end
                if self.itemDescLb then
                    self.itemDescLb:setVisible(false)
                end
            end
        end
        self.confirmBtn=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",hideMask,4,getlocal("confirm"),25)
        self.confirmBtn:setAnchorPoint(ccp(0.5,0.5))
        local boxSpMenu3=CCMenu:createWithItem(self.confirmBtn)
        boxSpMenu3:setPosition(ccp(self.maskSp:getContentSize().width/2,self.maskSp:getContentSize().height/2-160))
        boxSpMenu3:setTouchPriority(-(self.layerNum-1)*20-9)
        self.maskSp:addChild(boxSpMenu3,2)

        self.confirmBtn:setEnabled(false)
        self.confirmBtn:setVisible(false)
    else
        self.confirmBtn:setEnabled(false)
        self.confirmBtn:setVisible(false)
    end

    if self.nameLb==nil then
        self.nameLb=G_addWrapLb(self.maskSp, ccp(self.maskSp:getContentSize().width/2,self.maskSp:getContentSize().height/2+60), item.name.." x"..item.num, 25, self.maskSp:getContentSize().width - 10, {anchorCcp=ccp(0.5,1), lbType="center", childNum=2})
        self.nameLb:setVisible(false)
    else
        self.nameLb:setString(item.name.." x"..item.num)
        self.nameLb:setVisible(false)
    end

    local isShowDesc=true
    for i=1,4 do
        if item.key=="r"..i then
            isShowDesc=false
        end
    end
    if isShowDesc==true then
        if self.itemDescLb==nil then
            self.itemDescLb=GetTTFLabelWrap(getlocal(item.desc),22,CCSizeMake(G_VisibleSizeWidth-180,300),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            self.itemDescLb:setAnchorPoint(ccp(0.5,1))
            self.itemDescLb:setPosition(ccp(self.maskSp:getContentSize().width/2,self.maskSp:getContentSize().height/2))
            self.maskSp:addChild(self.itemDescLb,2)
            self.itemDescLb:setVisible(false)
        else
            self.itemDescLb:setString(getlocal(item.desc))
            self.itemDescLb:setVisible(false)
        end
    else
        if self.itemDescLb then
            self.itemDescLb:setVisible(false)
        end
    end

    local function playEndCallback()
        local str=G_showRewardTip(self.reward,false)
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)

        self:refresh()

        if self.confirmBtn then
            self.confirmBtn:setEnabled(true)
            self.confirmBtn:setVisible(true)
        end
        
        if self.touchEnabledSp then
            self.touchEnabledSp:setVisible(false)
            self.touchEnabledSp:setPosition(ccp(10000,0))
        end
        if self.acTbdzzDialog then
            self.acTbdzzDialog.canClickTab=true
        end

        if self.nameLb then
            self.nameLb:setVisible(true)
        end
        if isShowDesc==true then
            if self.itemDescLb then
                self.itemDescLb:setVisible(true)
            end
        end
    end

    local delay1=CCDelayTime:create(0.3)
    local scale1=CCScaleTo:create(0.4,150/rewardIcon:getContentSize().width/scale)
    local scale2=CCScaleTo:create(0.4,100/rewardIcon:getContentSize().width/scale)
    local tx,ty=self.maskSp:getPosition()
    local mvTo=CCMoveTo:create(0.3,ccp(tx,ty+150))
    local scale3=CCScaleTo:create(0.1,200/rewardIcon:getContentSize().width/scale)
    local scale4=CCScaleTo:create(0.2,120/rewardIcon:getContentSize().width/scale)
    local delay2=CCDelayTime:create(0.2)
    local callFunc=CCCallFuncN:create(playEndCallback)
    
    local acArr=CCArray:create()
    acArr:addObject(delay1)
    acArr:addObject(mvTo)
    acArr:addObject(scale3)
    acArr:addObject(scale4)
    acArr:addObject(delay2)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    self.rewardIconBg:runAction(seq)
end


function acTbdzzTab1:tick()
end

function acTbdzzTab1:subtick()
end

function acTbdzzTab1:refresh()
    if self and self.bgLayer then
        local vo = acTbdzzVoApi:getAcVo()
        local itemNum = acTbdzzVoApi:getItemNum()
        if itemNum >= vo.acCfg.mulNums * self.itemCfg.num then
            self.tenCostItemNode:setVisible(true)
            self.tenCostGemNode:setVisible(false)
        else
            self.tenCostItemNode:setVisible(false)
            self.tenCostGemNode:setVisible(true)
        end

        if itemNum >= self.itemCfg.num then
            self.oneCostItemNode:setVisible(true)
            self.oneCostGemNode:setVisible(false)
        else
            self.oneCostItemNode:setVisible(false)
            self.oneCostGemNode:setVisible(true)
        end

        self.itemCountLb:setString("x"..itemNum)
        if itemNum <= 0 then
            self.itemCountLb:setColor(G_ColorRed)
        else
            self.itemCountLb:setColor(G_ColorWhite)
        end

        if self.playBtn then
            self.playBtn:setEnabled(true)
        end
        if self.playTenBtn then
            self.playTenBtn:setEnabled(true)
        end

    end
end

function acTbdzzTab1:dispose()
    if self.touchEnabledSp then
        self.touchEnabledSp:removeFromParentAndCleanup(true)
        self.touchEnabledSp=nil
    end
    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.rewardList=nil
    self.reward=nil
    self.cellHeight=nil
    self.halo=nil
    self.tickIndex=nil
    self.tickInterval=nil
    self.tickConst=nil
    self.haloPos=nil   
    self.haloPos=nil
    self.slowStart=false
    self.endIdx=nil
    self.tenPlayFlag=nil
    self.count=nil
    self.lotteryCallBack=nil
    self.endFlag=nil
    self.tenInterval=nil
    self.tenIntervalNum=nil
    self.rewardTenTb=nil
    self.endIdxTb=nil 
    self=nil
end