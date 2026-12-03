-- 活动 2022年端午节活动 龙舟竞赛
acLzjsDialog={}

function acLzjsDialog:new()
    local nc={
    }

    setmetatable(nc,self)
    self.__index=self

    nc.shipTb = {}
    nc.scheduleBoxTb = {}
    nc.selectShipIndex = nil
    -- nc.useItemLbTb = {}
    nc.shipYTb = {}
  

    return nc
end

function acLzjsDialog:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    self:initTableView()
    return self.bgLayer
end

function acLzjsDialog:initTableView()
    if allianceVoApi:isHasAlliance()==false then
        local function cancelBack()
            self.parent:close()
        end
        local function confirm()
            allianceVoApi:showAllianceDialog(self.layerNum + 10)    
            self.parent:close()
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cancelBack,getlocal("dialog_title_prompt"),getlocal("ac_unitepower_tab1_lb5"),nil,self.layerNum + 10,nil,nil,confirm,getlocal("cancel"),getlocal("alliance_email_title3"))
		return
    end
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    local function refreshFunc()
        self:initContent()
    end
    acLzjsVoApi:requestInitData(refreshFunc)
end

function acLzjsDialog:initContent()
    self.vo = acLzjsVoApi:getAcVo()
    local appearVersion = acLzjsVoApi:getAppear()
    self.appearVersion = appearVersion
    -- 背景
    local imgPath = "public/acLzjs/ac_lzjs_bkg.jpg"
    if self.appearVersion == 3 then
        imgPath = "public/acLzjs/ac_lzjs_bkg_v3.jpg"
    end
    local contentBkg = G_addSp_noPlist(self.bgLayer, imgPath, ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1, scale=1})

    -- 道具背景
    local botBkg
    if appearVersion == 3 then
        botBkg = G_addSp_noPlist(self.bgLayer, "public/acLzjs/ac_lzjs_botBg_v3.png", ccp(0, 0), {anchorCcp=ccp(0, 0), childNum=1, scale=1})
    else
        botBkg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "ac_lzjs_bottomBkg.png", CCRect(110,52,1,1), CCSizeMake(G_SW, 100), {anchorCcp=ccp(0, 0), childNum=3})
    end

    -- 渐变条
    local startBg = G_addSp(self.bgLayer, ccp(0, botBkg:getPositionY()+G_getH(botBkg)), "ac_lzjs_startBg.png", {anchorCcp=ccp(0, 0), childNum=3})
    startBg:setScaleX(G_SW/G_getW(startBg))

    -- 活动时间、i、当前哪个阶段、当前阶段剩余时间、排行奖励展示
    self:addInfoAndTimeLb()

    self.proBeginY = G_is5x(170, 100)
    -- 船的最大移动距离
    self.maxMoveDistance = (G_SH - 310 - 400)/2
    -- 两艘船最大的差距
    local scoreArr = acLzjsVoApi:getAcCfg("rewardList")[self.stageNum]
    self.maxScoreDistance = scoreArr[SizeOfTable(scoreArr)].distance
    self.pixelPercent = self.maxMoveDistance/self.maxScoreDistance -- 像素比例
    self.shipCenterY = 400 + self.maxMoveDistance -- 船的中线位置
    self.relativeShipDistance = self.maxScoreDistance/2
    
    
    -- 展示结算通知弹板
    self:showNoticeDialog()

    -- 竞赛进度值
    self:addScheduleBar()

    -- 使用道具的部分
    self:addItemUseContent()

    -- 底下的道具获取展示部分
    self:refreshItemContent()

    -- 粽子礼盒
    local function showPropBuy()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:showItemBuy()

    end
    if appearVersion == 3 then
        local function jumpFunc()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            G_closeAllCommonDialog()
            mainUiQuickBtn:showDailyHappy("tjlb")
        end
        local btn_tjlb,btn_tjlbMenu = G_addBtn(self.bgLayer, self.layerNum + 10, ccp(G_SW-50, botBkg:getPositionY()+G_getH(botBkg)+60), "", "ac_xzzz_iconTjlb.png", "ac_xzzz_iconTjlb.png", jumpFunc, {anchorCcp=ccp(0.5, 0.5),childNum = 10})
        local enterSp = G_addOneEff(btn_tjlb, ccp(G_getW(btn_tjlb)/2, G_getH(btn_tjlb)/2+15), 9, "ac_xzzz_tjlbEff", {anchorCcp=ccp(0.5, 0.5),delay=0.1,startIdx=0,blendInfo={GL_SRC_ALPHA, GL_ONE},scale=1})
        -- G_addLb(btn_tjlb, ccp(G_getW(btn_tjlb)/2,5), getlocal("activity_tjlb_title"), G_getLS(20, 18), {anchorCcp = ccp(0.5, 1),childNum=3})
    else
        local btnBuy = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-10, botBkg:getPositionY()+G_getH(botBkg)+10), " ", "ac_lzjs_propBuyEnter_v"..appearVersion..".png", "ac_lzjs_propBuyEnter_v"..appearVersion..".png", showPropBuy, {anchorCcp=ccp(1, 0), childNum=4, touchNum = 2})
        local maxSpNum = 9
        local effPos = ccp(G_getW(btnBuy)/2, G_getH(btnBuy)/2)
        if appearVersion == 2 then
            maxSpNum = 8
            effPos = ccp(G_getW(btnBuy)/2, G_getH(btnBuy)/2 + 8)
        end
        local effectName = "ac_lzjs_iconEff_v"..appearVersion.."_"
        local effSp = G_addOneEff(btnBuy, effPos, maxSpNum, effectName ,{startIdx=0,delay=0.1})
        G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
    end
end

function acLzjsDialog:showItemBuy()
    local function closeCallFunc()
        -- 刷新界面道具数量展示
        if G_checkCanRrefreshAfterRequest(self) == true then
            self:refreshItemContent()
        end
    end
    acLzjsVoApi:showPropBuySD(self.layerNum+1, closeCallFunc)
end

function acLzjsDialog:addInfoAndTimeLb()
    local fontSize = G_getLS(20, 18)
    local timeStr1 = acLzjsVoApi:getTimeStr()
    local appearVersion = acLzjsVoApi:getAppear()
    -- 活动时间、i
    local offsetY = 0
    local sy=G_SH - 110
    if appearVersion == 3 then
        offsetY = 70
        sy = sy - offsetY
    end
    local timeBg = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-80), "ac_lzjs_timeBg.png", {anchorCcp=ccp(0.5, 1), childNum=2})
    timeBg:setScaleX(G_SW/G_getW(timeBg))
    local timeLabel1 = G_addWrapLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel").." : "..timeStr1, fontSize, G_getW(self.bgLayer) - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum = 3})
    
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, sy), 4, "ac_lzjsv"..appearVersion.."_info", {childNum=3, anchorCcp=ccp(1, 0.5), paramTb={{}, {}, {acLzjsVoApi:getAcCfg("pRankScoreLimit"), acLzjsVoApi:getAcCfg("aRankDistanceLimit")}}})

    local stageNum, stageLeftTime = acLzjsVoApi:getCurStageNum()
    self.stageNum = stageNum

    if self.vo.acCfg.stages > 1 then  --总阶段大于1
         -- 阶段数
        local stageBg = G_addSp(self.bgLayer, ccp(0, G_SH-125), "ac_lzjs_stageNumBg.png", {anchorCcp=ccp(0, 1), childNum=3})
        local lbX = 25
        self.stageNumLb = G_addLb(stageBg, ccp(lbX, G_getH(stageBg) - 15), getlocal("ac_lzjs_lb_curStage", {stageNum}), G_getLS(24, 22), {anchorCcp=ccp(0, 1), childNum=1})
        -- 当前阶段剩余时间
        local timeStr = GetTimeStrForFleetSlot(stageLeftTime)
        self.leftTimeLb = G_addLb(stageBg, ccp(lbX, self.stageNumLb:getPositionY() - G_getH(self.stageNumLb) - 10), getlocal("ac_lzjs_lb_leftTime", {timeStr}), G_getLS(20, 18), {anchorCcp=ccp(0, 1), childNum=1})
    end
   
    -- 排行奖励预览
    self:refreshRPreview()

    -- 排行榜界面入口
    local function showRankSD()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        acLzjsVoApi:showRankDialog(self.layerNum+1)
    end
    local btnRankEnter = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW - 40, G_SH-155 - offsetY), " ", "ac_lzjs_rankBtn.png", "ac_lzjs_rankBtn.png", showRankSD, {anchorCcp=ccp(0.5, 1), childNum=3, touchNum = 1})

    -- 阶段奖励预览
    local function showRPreviewSD()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        acLzjsVoApi:showRPreviewSD(self.layerNum+1)
    end

    local btnStageRPreview = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW - 40, G_SH-230 - offsetY), " ", "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", showRPreviewSD, {anchorCcp=ccp(0.5, 1), childNum=3, touchNum = 1})
end

-- 结算通知弹板
function acLzjsDialog:showNoticeDialog()
    local vo = acLzjsVoApi:getAcVo()
    local appearVersion = acLzjsVoApi:getAppear()
    if appearVersion == 3 then
        local perStageTime = acLzjsVoApi:getAcCfg("stageDays") * 86400
        if (base.serverTime - vo.st) > perStageTime then
            local hasShow = acLzjsVoApi:getResultShowFlag(1)
            if hasShow == 0 then
                local function openFunc()
                    -- 打开结算弹板
                    acLzjsVoApi:setResultShowFlag(1, 1)
                    acLzjsVoApi:showResultNoticeDialog(self.layerNum+1,1)
                end
                acLzjsVoApi:requestRankData(openFunc)
            end
        end
    else
        if self.stageNum <= 1 then -- 第一阶段未结束
            do return end
        end
        local lastSatge = self.stageNum-1
        local hasShow = acLzjsVoApi:getResultShowFlag(lastSatge) -- 上一阶段的结算弹板展示状态
        if hasShow == 0 then
            local function openFunc()
                -- 打开结算弹板
                acLzjsVoApi:setResultShowFlag(lastSatge, 1)
                acLzjsVoApi:showResultNoticeDialog(self.layerNum+1, lastSatge)
            end
            acLzjsVoApi:requestRankData(openFunc)
        end
    end
end

function acLzjsDialog:refreshRPreview()
    -- if self.previewBg and tolua.cast(self.previewBg, "LuaCCScale9Sprite") then
    --     self.previewBg:removeFromParentAndCleanup(true)
    --     self.previewBg = nil
    -- end
    -- self.previewBg = G_addScale9Sp(self.bgLayer, ccp(G_SW - 75, G_SH-185), "BlackAlphaBg.png", CCRect(9,9,1,1), CCSizeMake(280, 60), {anchorCcp=ccp(1, 0.5), childNum=3, opacity=0})
    -- local stageRCfg = acLzjsVoApi:getStageRewardCfg()
    -- local rCfg = FormatItem(stageRCfg.r, nil, true)
    -- local iconX = 5
    -- local iconSize = 60
    -- local iconInterval = 10
    -- for k, v in pairs(rCfg) do
    --     local itemIcon, iconScale = G_getItemIcon(v, iconSize, true, self.layerNum)
    --     if itemIcon then
    --         -- 图标
    --         itemIcon:setAnchorPoint(ccp(0, 0.5))
    --         itemIcon:setPosition(ccp(iconX, G_getH(self.previewBg)/2))
    --         itemIcon:setTouchPriority(-(self.layerNum-1)*20-1)
    --         self.previewBg:addChild(itemIcon,1)

    --         -- 数量
    --         local itemNumLb = G_addLb(itemIcon, ccp(G_getW(itemIcon) - 5, 5), "x"..v.num, 20/iconScale, {anchorCcp=ccp(1, 0), childNum=1})
    --         iconX = iconX + iconSize + iconInterval
    --     end
    -- end
end

function acLzjsDialog:refreshItemContent()
    if self.itemNode and tolua.cast(self.itemNode, "CCNode") then
        self.itemNode:removeFromParentAndCleanup(true)
        self.itemNode = nil
    end

    local propList = acLzjsVoApi:getAcCfg("propList")

    -- 三种道具
    local itemNode=CCNode:create()
    itemNode:setAnchorPoint(ccp(0.5, 0.5))
    itemNode:setPosition(ccp(G_SW/2, 35))
    self.bgLayer:addChild(itemNode, 3)
    
    self.itemNode=itemNode

    local function getHandler(object, name, tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 活动结束了
        local vo=acLzjsVoApi:getAcVo()
        if activityVoApi:isStart(vo)==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),30)
            do return end
        end
        
        local appearVersion = acLzjsVoApi:getAppear()
        if appearVersion == 3 then
            self:showItemBuy()
        else
            local waysTb = propList[tag].getAc
            local function closeCallFunc()
                self:showItemBuy()
            end
            acLzjsVoApi:showPropGetWaysSD(self.layerNum + 1, getlocal("tactical_getWay"), "lzjs", waysTb, closeCallFunc)
        end
    end

    local function itemIconTouch(param)
        if param and param[1] then
            -- 道具信息弹板
            acLzjsVoApi:showItemInfoSD(self.layerNum + 1, param[1])
        end
    end

    local nodeW = 0
    local iconSize = 70
    for k, v in pairs(propList) do

        local itemInfo = FormatItem(v.prop, nil, true)[1]
        local ownNum = acLzjsVoApi:getAcItemNum(itemInfo.key)

        local icon,scale=G_getItemIcon(itemInfo, iconSize, false, self.layerNum, itemIconTouch, nil, nil, nil, {k}, nil, nil, nil, nil, nil, 1)
        if icon then
            -- 图标
            icon:setAnchorPoint(ccp(0, 0.5))
            icon:setPosition(ccp(nodeW, 0))
            icon:setTouchPriority(-(self.layerNum-1)*20-3)
            itemNode:addChild(icon,1)
            icon:setScale(scale)
            nodeW = nodeW + iconSize + 5
            
            -- 数量
            local numLb = G_addLb(itemNode, ccp(nodeW, icon:getPositionY()), "x"..ownNum, 20, {anchorCcp=ccp(0, 0.5), childNum=1})
            nodeW = nodeW + G_getW(numLb) + 5

            -- 获取途径
            local getSp = G_addSp(itemNode, ccp(nodeW, icon:getPositionY()), "newUI_plusBtn.png", {anchorCcp=ccp(0, 0.5), tag=k, layerNum=self.layerNum, callFun=getHandler, touchNum=2})
            nodeW = nodeW + G_getW(getSp) + 25
        end

        -- 刷新使用道具部分的道具数量
        -- if self.useItemLbTb[k] and tolua.cast(self.useItemLbTb[k], "CCLabelTTF") then
        --     self.useItemLbTb[k]:setString(FormatNumber(ownNum))
        -- end
    end

    itemNode:setContentSize(CCSizeMake(nodeW,1))
end

function acLzjsDialog:addScheduleBar()
    if self.scheduleBg and tolua.cast(self.scheduleBg, "LuaCCScale9Sprite") then
        self.scheduleBg:removeFromParentAndCleanup(true)
        self.scheduleBg = nil
    end
    self.scheduleBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9,9,1,1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0, 0), childNum=2, opacity=0})
    
    -- 进度条
    local proX = 15
    local scoreTotal = acLzjsVoApi:getSelfAllianceScore() -- 当前总积分
    local per = self:getPercentageValue(scoreTotal)
    local appearVersion = acLzjsVoApi:getAppear()

    local scaleX = 1
    if G_is5x(1, 0)==0 then  --ipad
        scaleX = 0.9
    end

    local proBg = CCSprite:createWithSpriteFrameName("ac_lzjs_proBg.png")
    proBg:setScaleX(scaleX)
    proBg:setAnchorPoint(ccp(0.5, 0.5))
    proBg:setPosition(proX, self.proBeginY + (G_getW(proBg) * scaleX)/2)
    proBg:setRotation(-90)
    self.proW = G_getW(proBg) * scaleX
    self.proX = proX
    self.scheduleBg:addChild(proBg,1)
   

    local pro = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("ac_lzjs_pro.png"))
    pro:setScaleX(scaleX)
    pro:setType(kCCProgressTimerTypeBar);
    pro:setMidpoint(ccp(0,0));
    pro:setBarChangeRate(ccp(1,0));
    pro:setAnchorPoint(ccp(0.5,0.5));
    pro:setPercentage(per);
    pro:setPosition(ccp(proBg:getPositionX(), proBg:getPositionY()))
    pro:setRotation(-90)
    self.scheduleBg:addChild(pro,2)

    self.proBar = pro

   

    -- 几个进度宝箱
    self:addScheduleBox()

    local stageNum, stageLeftTime, realStageNum, totalStages = acLzjsVoApi:getCurStageNum()
    if realStageNum > totalStages then
        G_addLb(self.scheduleBg, ccp(G_SW/2, self.shipCenterY), getlocal("acOver"), G_getLS(24, 20), {anchorCcp=ccp(0.5, 0.5), childNum=3, fColor=G_ColorRed})
        do return end
    end

    -- 军团分组数据
    local scoreList, awardTbSize, maxPoint=self:getMaxScore()
    local groupInfo = acLzjsVoApi:getAllianceGroupData()
    local groupNum = SizeOfTable(groupInfo)
    self.groupInfo = groupInfo

    local selfZoneId = base.curZoneID
    local selfAlliance = allianceVoApi:getSelfAlliance()
    local selfAid = selfAlliance and selfAlliance.aid or nil
    local beginX = 170
    local shipInterval = 105
    local function shipTouch(object, name, tag)
        self.selectShipIndex = tag
        self:addItemUseContent()
    end
    for i = 1, groupNum, 1 do
        -- {服务器，军团id，军团名字，军团积分，排名},
        local singleInfo = groupInfo[i] -- 单个军团的数据
        local zoneID = singleInfo[1]
        local aid = singleInfo[2] -- 军团id
        local allianceName = singleInfo[3] -- 军团名字
        local scoreValue = singleInfo[4] or 0 -- 积分值
        local rankNum = singleInfo[5] -- 排名
        local flagInfo = singleInfo[6] -- 旗帜

        -- 船的图片
        local distance = scoreValue - self.relativeShipDistance
        local absNewDistance = math.abs(distance) -- 距离的绝对值
        local shipY
        if distance >= 0  then
            shipY = self.shipCenterY + math.min(self.maxScoreDistance, absNewDistance)*self.pixelPercent
        else
            shipY = self.shipCenterY - math.min(self.maxScoreDistance, absNewDistance)*self.pixelPercent
        end

        local shipStr = "ac_lzjs_shipSp_v"..appearVersion..".png"
        if selfAid and G_checkIsSameString(selfAid, aid) == true and G_checkIsSameString(selfZoneId, zoneID) == true then
            shipStr = "ac_lzjs_shipSp1_v"..appearVersion..".png"
        end
        self.shipYTb[i] = shipY

        if appearVersion == 3 then
            shipStr = "ac_lzjs_shipSp_v2.png"
        end
        local shipSp = G_addSp(self.scheduleBg, ccp(beginX, shipY), shipStr, {anchorCcp=ccp(0.5, 1), tag=i, layerNum=self.layerNum, callFun=shipTouch, touchNum=2, childNum=2})
        -- 水波
        local wavesEffSp = G_addOneEff(self.scheduleBg, ccp(beginX, shipY-G_getH(shipSp)+90), 9, "ac_lzjs_waterEff_",{startIdx=0,delay=0.1,isblend=true,tag=200+i, anchorCcp=ccp(0.5, 1)})
        G_setBlendFunc(wavesEffSp, GL_SRC_ALPHA, GL_ONE)

        -- 军团名字背景
        local allianceNameBg = G_addSp(shipSp, ccp(G_getW(shipSp)/2, G_getH(shipSp)), "ac_lzjs_allianceNameBg.png", {anchorCcp=ccp(0.5, 0)})

        -- 军团名字
        local shipNameLb = G_addLb(shipSp, ccp(allianceNameBg:getPositionX()-G_getW(allianceNameBg)/2 + 45, allianceNameBg:getPositionY()+G_getH(allianceNameBg)/2), allianceName, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1, tag=111})
        local rankLb = G_addLb(shipSp, ccp(allianceNameBg:getPositionX()-G_getW(allianceNameBg)/2 + 20, allianceNameBg:getPositionY()+G_getH(allianceNameBg)/2), rankNum, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1, tag=333})
        -- 进度值
        local scoreBg = G_addSp(shipSp, ccp(G_getW(shipSp)/2, 10), "ac_lzjs_numBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
        local scoreLb = G_addLb(shipSp, ccp(G_getW(shipSp)/2, -10), scoreValue, G_getLS(20, 18), {anchorCcp=ccp(1, 1), childNum=3, tag=222})
        scoreLb:setPositionX(G_getW(shipSp)/2-G_getH(scoreLb)/2)
        scoreLb:setRotation(-90)
        table.insert(self.shipTb, shipSp)
        beginX = beginX + shipInterval

        -- 军团旗帜
        if flagInfo then
            if type(flagInfo)=="table" and SizeOfTable(flagInfo)==SizeOfTable(allianceFlagCfg.list) then
                self:addAllianceFlag(shipSp, flagInfo)
            else
                local flagTb = allianceFlagVoApi:getDefaultFlag(allianceName)
                self:addAllianceFlag(shipSp, flagTb)                    
            end
        end

    end

end

function acLzjsDialog:addScheduleBox()
    local scoreList, awardTbSize, maxPoint=self:getMaxScore()
    local scoreTotal = acLzjsVoApi:getSelfAllianceScore() -- 当前总积分
    local perH = self.proW/awardTbSize
    local function boxTouch(object, name, tag)
        -- 活动最后一个阶段已经结束了
        local stageNum, stageLeftTime, realStageNum, totalStages = acLzjsVoApi:getCurStageNum()
        if realStageNum > totalStages then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),30)
            do return end
        end

        local boxIndex = tag - 1000
        local scoreArr = acLzjsVoApi:getAcCfg("rewardList")[self.stageNum]
        local sScore = acLzjsVoApi:getSelfScore()-- 个人贡献进度
        local needScore = acLzjsVoApi:getAcCfg("rewardNeedPScore") -- 个人领奖需要的贡献进度
        local aScore = acLzjsVoApi:getSelfAllianceScore() -- 当前军团前进进度
        local hasGot = acLzjsVoApi:checkHasGet(boxIndex) -- 领取过了没
        local singleCfg = scoreArr[boxIndex]

        local tipStr = ""
        if singleCfg.distance > aScore then -- 军团进度不够
            -- 奖励预览
            local rCfg = scoreArr[boxIndex]
            local function btnCallFunc()

            end
            G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), getlocal("confirm"), btnCallFunc,{},{rCfg.r}, getlocal("ac_fhjtb_lb_scheduleRewardTitle"), nil, true)
            do return end
        elseif sScore < needScore then -- 军团进度不够或者个人积分值不够
            tipStr = getlocal("ac_lzjs_tips_stageRewardGet1", {needScore})
        elseif hasGot == true then -- 奖励已领取
            tipStr = getlocal("ac_nyx_reward_desc1_3")
        end
        if tipStr ~= "" then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
            do return end
        end
        
        local function getCallBack()
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:refreshSchedule()
            end
        end
        acLzjsVoApi:getBoxReward(boxIndex, getCallBack)
    end
    for i = 1, awardTbSize, 1 do
        local needSchedule = scoreList[i].distance -- 目标进度
        local boxY = self.proBeginY + i * perH
        local canReward = acLzjsVoApi:checkBoxRewardCanGet(i)
        -- 光标
        local arrowSpDark = G_addSp(self.scheduleBg, ccp(self.proX+15, boxY), "ac_lzjs_arrowDark.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, tag=3000+i})
        local arrowSpLight = G_addSp(self.scheduleBg, ccp(self.proX+15, boxY), "ac_lzjs_arrowLight.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, tag=4000+i})
        if scoreTotal >= needSchedule then
            arrowSpDark:setVisible(false)
            arrowSpLight:setVisible(true)
        else
            arrowSpDark:setVisible(true)
            arrowSpLight:setVisible(false)
        end
        -- 宝箱
        local boxPic = "ac_lzjs_box.png" -- 不能领取的
        if acLzjsVoApi:checkHasGet(i) then -- 领过的
            boxPic = "ac_lzjs_boxOpend.png"
        end
        local appearVersion = acLzjsVoApi:getAppear()
        if appearVersion > 2 then
            boxPic = "ac_lzjs_box_v" .. appearVersion .. ".png" -- 不能领取的
            if acLzjsVoApi:checkHasGet(i) then -- 领过的
                boxPic = "ac_lzjs_boxOpend_v" .. appearVersion .. ".png"
            end
        end
        local boxSp = G_addSp(self.scheduleBg, ccp(self.proX+50, boxY+35), boxPic, {anchorCcp=ccp(0.5, 0.5), childNum=3, tag=1000+i, layerNum=self.layerNum, callFun=boxTouch, touchNum=2})
        boxSp:setScale(70/G_getW(boxSp))
        -- 光效
        local boxEffSp = G_addOneEff(self.scheduleBg, ccp(boxSp:getPositionX(), boxSp:getPositionY()-10), 9, "ac_lzjs_iconEff_v1_",{startIdx=0, delay=0.1, anchorCcp=ccp(0.5, 0.5), childNum=4, tag=2000+i, scale=0.8})
        G_setBlendFunc(boxEffSp, GL_SRC_ALPHA, GL_ONE)
        boxEffSp:setVisible(canReward == true)

        local scoreNumLb = G_addLb(self.scheduleBg, ccp(boxSp:getPositionX(), boxY), needSchedule, 18, {anchorCcp=ccp(0.5, 0.5), childNum=3})
    end
end

-- 保留各赛道军团的原始赛道顺序
function acLzjsDialog:sortGroupInfo()
    local oldGroupInfo = self.groupInfo
    local newGroupInfo = acLzjsVoApi:getAllianceGroupData()
    local existTb = {} -- 在新的分组信息里面仍旧存在的军团
    local newJoin = {} -- 新加进来分组的军团
    local retTb = {}
    for k, v in pairs(newGroupInfo) do
        local newZoneId = v[1]
        local newAid = v[2]
        local isOld = false
        local oldIndex
        for kk, vv in pairs(oldGroupInfo) do
            if G_checkIsSameString(newZoneId, vv[1]) == true and G_checkIsSameString(newAid, vv[2]) == true then
                isOld = true
                oldIndex = kk
                do break end
            end
        end
        if isOld == true and oldIndex then
            existTb["index"..oldIndex] = v
            retTb[oldIndex] = v
        else
            table.insert(newJoin, v)
        end
    end

    local startIndex = 1
    for i = 1, 4, 1 do
        if existTb["index"..i] == nil and newJoin[startIndex] ~= nil then
            retTb[i] = newJoin[startIndex]
            startIndex = startIndex + 1
        end        
    end
    return retTb
end

function acLzjsDialog:refreshSchedule()
    local scoreList, awardTbSize, maxPoint=self:getMaxScore()
    local groupInfo = self:sortGroupInfo()
    -- local groupInfo = acLzjsVoApi:getAllianceGroupData()
    local groupNum = SizeOfTable(groupInfo)

    -- 进度值
    local scoreTotal = acLzjsVoApi:getSelfAllianceScore() -- 当前总积分
    local per = self:getPercentageValue(scoreTotal)
    if self.proBar and tolua.cast(self.proBar, "CCProgressTimer") then
        self.proBar:setPercentage(per)
    end

    for i = 1, awardTbSize, 1 do
        local needSchedule = scoreList[i].distance -- 目标进度
        local canReward = acLzjsVoApi:checkBoxRewardCanGet(i)
        -- 箱子
        local boxSp = self.scheduleBg:getChildByTag(1000+i)
        if boxSp and tolua.cast(boxSp, "LuaCCSprite") then
            local boxPic = "ac_lzjs_box.png" -- 不能领取的
            if acLzjsVoApi:checkHasGet(i) then -- 领过的
                boxPic = "ac_lzjs_boxOpend.png"
            end

            local appearVersion = acLzjsVoApi:getAppear()
            if appearVersion > 2 then
                boxPic = "ac_lzjs_box_v" .. appearVersion .. ".png" -- 不能领取的
                if acLzjsVoApi:checkHasGet(i) then -- 领过的
                    boxPic = "ac_lzjs_boxOpend_v" .. appearVersion .. ".png"
                end
            end
            boxSp:initWithSpriteFrameName(boxPic)

        end
        -- 箱子特效
        local boxEffSp = self.scheduleBg:getChildByTag(2000+i)
        if boxEffSp and tolua.cast(boxEffSp, "CCSprite") then
            boxEffSp:setVisible(canReward == true)
        end

        -- 箭头
        local arrowSpDark = self.scheduleBg:getChildByTag(3000+i)
        local arrowSpLight = self.scheduleBg:getChildByTag(4000+i)
        if arrowSpDark and tolua.cast(arrowSpDark, "LuaCCSprite") and arrowSpLight and tolua.cast(arrowSpLight, "LuaCCSprite") then
            if scoreTotal >= needSchedule then
                arrowSpDark:setVisible(false)
                arrowSpLight:setVisible(true)
            else
                arrowSpDark:setVisible(true)
                arrowSpLight:setVisible(false)
            end
        end

    end

    -- 船
    local selfZoneId = base.curZoneID
    local selfAlliance = allianceVoApi:getSelfAlliance()
    local selfAid = selfAlliance and selfAlliance.aid or nil
    local appearVersion = acLzjsVoApi:getAppear()

    for i1 = 1, groupNum, 1 do
        local shipSp = self.scheduleBg:getChildByTag(i1)
        if shipSp and tolua.cast(shipSp, "LuaCCSprite") then
            -- 位置
            local singleInfo = groupInfo[i1] -- 单个军团的数据
            local oldScoreValue = self.groupInfo[i1][4] or 0 -- 旧的积分值
            local scoreValue = singleInfo[4] or 0 -- 积分值
            local rankNum = singleInfo[5] -- 排名
            local allianceName = singleInfo[3] -- 军团名字
            local aid = singleInfo[2]
            local zoneID = singleInfo[1]
            local flagInfo = singleInfo[6]
            -- 船的图片
            local shipStr = "ac_lzjs_shipSp_v"..appearVersion..".png"
            local effStr = "ac_lzjs_shipMove1_"
            if selfAid and G_checkIsSameString(selfAid, aid) == true and G_checkIsSameString(selfZoneId, zoneID) == true then
                shipStr = "ac_lzjs_shipSp1_v"..appearVersion..".png"
                effStr = "ac_lzjs_shipMove2_"
            end
            if appearVersion == 3 then
                shipStr = "ac_lzjs_shipSp_v2.png"
            end
            shipSp:initWithSpriteFrameName(shipStr)
            -- 位置
            local oldDistance = oldScoreValue - self.relativeShipDistance
            local absOldDistance = math.abs(oldDistance) -- 距离的绝对值
            local distance = scoreValue - self.relativeShipDistance
            local absNewDistance = math.abs(distance) -- 距离的绝对值
            local shipX = shipSp:getPositionX()
            local shipY
            if distance >= 0  then
                shipY = self.shipCenterY + math.min(self.maxScoreDistance, absNewDistance)*self.pixelPercent
            else
                shipY = self.shipCenterY - math.min(self.maxScoreDistance, absNewDistance)*self.pixelPercent
            end
            shipSp:setAnchorPoint(ccp(0.5, 1))

            if self.groupInfo[i1] and self.groupInfo[i1][4] and scoreValue and i1 == self.selectShipIndex then
            -- end
            -- if self.shipYTb[i1] and shipY ~= self.shipYTb[i1] then
                local difference = scoreValue - self.groupInfo[i1][4]
                if difference ~= 0 then
                    -- self:addNumEff(shipSp, difference)
                    local tipStr = ""
                    if difference > 0 then
                        tipStr = getlocal("ac_lzjs_tips_distanceTips1", {difference})
                    else
                        tipStr = getlocal("ac_lzjs_tips_distanceTips2", {math.abs(difference)})
                    end
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
                end

                -- 船移动的特效
                local showMoveEff = true
                if distance > 0 and absNewDistance <= absOldDistance then -- 距离缩小了
                    showMoveEff = false
                    if oldDistance < 0 then
                        showMoveEff = true
                    end
                elseif distance < 0 and (absNewDistance >= absOldDistance or oldDistance > 0) then
                    showMoveEff = false
                end
                if appearVersion == 1 and showMoveEff == true then
                    local function effEnd()
                        shipSp:setOpacity(255)
                    end
                    shipSp:setOpacity(0)
                    local effSp = G_addOneEff(shipSp, getCenterPoint(shipSp), 15, effStr,{isRemove=true,isOne=true,startIdx=0,delay=0.05,isblend=false,callBack=effEnd})
                end

                -- shipSp:setPositionY(shipY)

                local move = CCMoveTo:create(0.2, ccp(shipX, shipY))
                -- local fade = CCFadeTo:create(time, opacity)
                -- local spawn = G_getActionSpawn({move, fade})
                local function endHandler()
                end
                local endFunc = CCCallFunc:create(endHandler)
                local seq = G_getActionSequence({move, endFunc})
                shipSp:runAction(seq)

                -- 水波
                local wavesEffSp = self.scheduleBg:getChildByTag(200+i1)
                if wavesEffSp and tolua.cast(wavesEffSp, "CCSprite") then
                    local waveMove = CCMoveTo:create(0.2, ccp(shipX, shipY-G_getH(shipSp)+90))
                    local seq = G_getActionSequence({waveMove})
                    wavesEffSp:runAction(seq)
                end
            end
            self.shipYTb[i1] = shipY
    
            -- 排行
            local shipNameLb = shipSp:getChildByTag(111)
            if shipNameLb and tolua.cast(shipNameLb, "CCLabelTTF") then
                shipNameLb:setString(allianceName)
            end
    
            -- 积分
            local scoreLb = shipSp:getChildByTag(222)
            if scoreLb and tolua.cast(scoreLb, "CCLabelTTF") then
                scoreLb:setString(scoreValue)
            end

            -- 军团名字
            local rankLb = shipSp:getChildByTag(333)
            if rankLb and tolua.cast(rankLb, "CCLabelTTF") then
                rankLb:setString(rankNum)
            end

            -- 军团旗帜
            local allianceSp = shipSp:getChildByTag(444)
            if allianceSp and tolua.cast(allianceSp, "CCSprite") then
                allianceSp:removeFromParentAndCleanup(true)
                allianceSp = nil
            end
            if flagInfo then
                if type(flagInfo)=="table" and SizeOfTable(flagInfo)==SizeOfTable(allianceFlagCfg.list) then
                    self:addAllianceFlag(shipSp, flagInfo)
                else
                    local flagTb = allianceFlagVoApi:getDefaultFlag(allianceName)
                    self:addAllianceFlag(shipSp, flagTb)                    
                end
            end

        end
    end

    self.groupInfo = groupInfo
end

-- 添加军团旗帜
function acLzjsDialog:addAllianceFlag(parent, flagInfo)
    local allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(flagInfo[1],flagInfo[2],flagInfo[3],flagInfo[4])
    if allianceSp then
        allianceSp:setScale(45/allianceSp:getContentSize().height)
        allianceSp:setAnchorPoint(ccp(0.5, 1))
        allianceSp:setPosition(ccp(G_getW(parent)/2, 35))
        allianceSp:setTag(444)
        parent:addChild(allianceSp, 2)

        allianceIcon:setAnchorPoint(ccp(0.5,0.5))
        allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
        allianceSp:addChild(allianceIcon,1)

        local pole = CCSprite:createWithSpriteFrameName("alliancePole.png")
        pole:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height+12)
        pole:setAnchorPoint(ccp(0.5,1))
        allianceSp:addChild(pole,-1)
    end
end

-- 刷新使用道具部分的位置
function acLzjsDialog:refreshItemUsePos()
    if self.itemUseBg and tolua.cast(self.itemUseBg, "LuaCCScale9Sprite") then
        local itemShowBg = self.itemUseBg:getChildByTag(1000)
        if itemShowBg then
            if self.selectShipIndex ~= nil then
                local selectShipSp = self.shipTb[self.selectShipIndex]
                itemShowBg:setPosition(selectShipSp:getPositionX(), selectShipSp:getPositionY()+20)
            end
        end
    end
end

-- 道具使用部分
function acLzjsDialog:addItemUseContent()
    if self.selectShipIndex == nil then
        do return end
    end
    if self.itemUseBg and tolua.cast(self.itemUseBg, "LuaCCScale9Sprite") then
        self.itemUseBg:removeFromParentAndCleanup(true)
        self.itemUseBg = nil
    end

    -- 隐藏道具使用弹板
    local function bgClick()
        self.selectShipIndex=nil
        self:removeItemUse()
    end
    self.itemUseBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9,9,1,1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0, 0), childNum=4, opacity=0, callFun=bgClick, layerNum=self.layerNum, touchNum=10})
    local itemShowBg = G_addSp(self.itemUseBg, ccp(9999, 9999), "ac_lzjs_ItemUseBg.png", {anchorCcp=ccp(0.5, 1), childNum=1, tag=1000})
    
    if self.selectShipIndex ~= nil then
        local selectShipSp = self.shipTb[self.selectShipIndex]
        itemShowBg:setPosition(selectShipSp:getPositionX(), selectShipSp:getPositionY()+20)
    end

    -- 几种道具
    local propList = acLzjsVoApi:getAcCfg("propList")
    local itemCount = SizeOfTable(propList)
    local itemWidth = 60
    local midW1=20
    local sx=G_getCenterSx(G_getW(itemShowBg), itemWidth, itemCount, midW1)
    local selfZoneId = base.curZoneID
    local selfAid = 0
    local selfAlliance=allianceVoApi:getSelfAlliance()
    if(selfAlliance~=nil)then
        selfAid=selfAlliance.aid
    end

    local selectAid = self.groupInfo[self.selectShipIndex][2]
    local selectZoneId = self.groupInfo[self.selectShipIndex][1]

    local isSelf = false
    if selfAid ~= 0 and G_checkIsSameString(selfAid, selectAid) == true and G_checkIsSameString(selectZoneId, selfZoneId) == true then
        isSelf = true
    end

    local function itemSpTouch(tag,object)

        -- 没军团
        if selfAlliance == nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_tzjw_sub1_tip3"),30)
            do return end
        end

        -- 活动最后一个阶段已经结束了
        local stageNum, stageLeftTime, realStageNum, totalStages = acLzjsVoApi:getCurStageNum()
        if realStageNum > totalStages then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),30)
            do return end
        end

        local propSingle = propList[tag]
        local itemInfo = FormatItem(propSingle.prop)[1]
        local ownNum = acLzjsVoApi:getAcItemNum(itemInfo.key)

        if ownNum <= 0 then -- 道具数量不足
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_gpsj_lb8", {itemInfo.name}),30)
            do return end
        end
        
        -- 使用道具
        local function useCallBack()
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:refreshSchedule()
                self:refreshItemContent()
                self:refreshItemUsePos() -- 刷新使用道具部分的位置
            end
        end
        if isSelf == true then
            acLzjsVoApi:useAcProp(tag, useCallBack, 1)
        else
            acLzjsVoApi:useAcProp(tag, useCallBack, 1, selectZoneId, selectAid)
        end
    end

    local bgPosTb = {
        ccp(30, 60),
        ccp(G_getW(itemShowBg)/2, 110),
        ccp(G_getW(itemShowBg)-30, 60)
    }

    for i=1, itemCount, 1 do
        local propSingle = propList[i]
        local acPropInfo = FormatItem(propSingle.prop)[1]
        local itemBg = G_addSp(itemShowBg, bgPosTb[i], "ac_lzjs_itemFrame.png", {anchorCcp=ccp(0.5, 0.5), childNum=3})

        -- local itemSp, itemScale = G_getItemIcon(acPropInfo, itemWidth, false, self.layerNum, itemSpTouch, nil, nil, nil, {acPropInfo, propSingle, i}, nil, nil, nil, nil, nil, 1)
        -- itemSp:setAnchorPoint(ccp(0.5, 0.5))
        -- itemSp:setPosition(getCenterPoint(itemBg))
        -- itemSp:setTouchPriority(-(self.layerNum-1)*20-11)
        -- itemBg:addChild(itemSp,1)

        local itemBtn = G_addBtn(itemBg, self.layerNum, getCenterPoint(itemBg), " ", acPropInfo.pic, acPropInfo.pic, itemSpTouch, {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum = 11, tag=i})
        itemBtn:setScale(itemWidth/G_getW(itemBtn))
        if (isSelf == true and propSingle.useObj == 2) or (isSelf == false and propSingle.useObj == 1) then
            itemBtn:setEnabled(false)
        else
            itemBtn:setEnabled(true)
        end
        -- local ownNum = acLzjsVoApi:getAcItemNum(propSingle.key)
        -- local ownNumLb = G_addLb(itemBg, ccp(G_getW(itemBg)/2, 10), FormatNumber(ownNum), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0), childNum=2})
        -- table.insert(self.useItemLbTb, ownNumLb)
    end
end

function acLzjsDialog:removeItemUse()
    if self.itemUseBg and tolua.cast(self.itemUseBg, "LuaCCScale9Sprite") then
        self.itemUseBg:removeFromParentAndCleanup(true)
        self.itemUseBg = nil
    end
end

-- 数字展示
function acLzjsDialog:addNumEff(parent, difference)
    local numBg = G_addScale9Sp(parent, ccp(G_getW(parent) + 10, G_getH(parent)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(200, 40), {anchorCcp=ccp(0, 0), childNum=1, opacity=0})
    local valueSpY = G_getH(numBg)/2
    local numStr = "+"..difference
    if difference < 0 then
        numStr = "-"..difference
    end
    G_addLb(numBg, ccp(0, valueSpY), numStr, 32, {anchorCcp=ccp(0, 0.5)})
    numBg:setScale(2)
    numBg:setVisible(false)

    local time1, time2, time3 = 0.2, 0.3, 0.5
    local delayTime = G_isLongLanguage() == true and 3 or 0
    local showDelay = CCDelayTime:create(delayTime)
    local iconScale1 = CCScaleTo:create(time1, time2, 0.5)
    local delay = CCDelayTime:create(time3)
    local iconScale2 = CCScaleTo:create(time2, 1)
    local iconScale3 = CCScaleTo:create(time1, 1.5)
    local function clean1()
        if numBg then
            numBg:removeFromParentAndCleanup(true)
            numBg = nil
        end
    end
    local function show()
        if numBg then
           numBg:setVisible(true)
        end
    end
    local showFunc = CCCallFunc:create(show)
    local cleanFunc = CCCallFunc:create(clean1)

    local acList1 = {showDelay, showFunc, iconScale1, delay, cleanFunc}
    local iconSeq = G_getActionSequence(acList1)
    numBg:runAction(iconSeq)
end

-- 当前阶段的最大进度值
function acLzjsDialog:getMaxScore()
    local scoreCfg = acLzjsVoApi:getAcCfg("rewardList")[self.stageNum]
	local awardTbSize = #scoreCfg
	local maxPoint=scoreCfg[awardTbSize].distance
    return scoreCfg, awardTbSize, maxPoint
end

-- 当前进度百分比
function acLzjsDialog:getPercentageValue(scoreTotal)
	local scoreList, awardTbSize, maxPoint=self:getMaxScore()
	local acPoint= math.min(scoreTotal, maxPoint)
	local function gerNexNum(i1)
		if i1<1 then
			return 0
		end
		return scoreList[i1].distance
	end

	local function getPer()
		local pW=100/awardTbSize
		local per=0
		for i=1,awardTbSize do
			local preNum=gerNexNum(i-1)
			local curNum=gerNexNum(i)
			
			if acPoint>=curNum then
				per=per+pW
			else
				per=per+(acPoint-preNum)/(curNum-preNum)*pW
				return per
			end
		end
		return per
	end
	local percent = getPer()
	return percent
end

function acLzjsDialog:tick()
    local vo=acLzjsVoApi:getAcVo()
    if activityVoApi:isStart(vo)==false then
        self:close()
        do return end
    end

    local stageNum, stageLeftTime = acLzjsVoApi:getCurStageNum()
    if self.stageNum ~= stageNum then
        -- 阶段值
        if self.stageNumLb and tolua.cast(self.stageNumLb, "CCLabelTTF") then
            self.stageNumLb:setString(getlocal("ac_lzjs_lb_curStage", {stageNum}))
        end
        -- 阶段奖励刷新
        self:refreshRPreview()
        self.stageNum = stageNum
    end


    if self.leftTimeLb and tolua.cast(self.leftTimeLb, "CCLabelTTF") then
        local timeTickStr = GetTimeStrForFleetSlot(stageLeftTime)
        self.leftTimeLb:setString(getlocal("ac_lzjs_lb_leftTime", {timeTickStr}))
    end
end

function acLzjsDialog:update()

end

function acLzjsDialog:dispose()
  
    G_rj("public/acLzjs/ac_lzjs_bkg.jpg")
    G_rj("public/acLzjs/ac_lzjs_botBg.png")
    G_rj("public/acLzjs/ac_lzjs_botBg_v3.png")
    self.layerNum = nil
    self.shipTb = {}
    self.scheduleBoxTb = {}
    self.selectShipIndex = nil
    -- self.useItemLbTb = {}

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end