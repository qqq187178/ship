-- 月圆祈福 抽奖界面
acMidAutumnLottery={}

function acMidAutumnLottery:new()
	local nc={}
    nc.bgLayer=nil
    nc.forbidLayer=nil
    nc.showList={}
    nc.cellNum=0
    nc.cellHeight=110
    nc.blessPropCost={}
    nc.costLb={}
    nc.isEnd=false
    nc.onceBlessBtn=nil
    nc.tenBlessBtn=nil
    nc.infoHeight=150
    nc.effectPosTb={{183,G_SH-760,195,G_SH-654,270,G_SH-500},{323,G_SH-760,318,G_SH-665,334,G_SH-517},{457,G_SH-760,465,G_SH-660,440,G_SH-512}}
    nc.effectEndPos={373,G_SH-383}
    nc.midautumnNode=nil
    nc.flick=nil
    nc.lotteryCallBack=nil
    nc.actionNode=nil
    nc.propSize=80
	setmetatable(nc, self)
	self.__index=self

	return nc
end	

function acMidAutumnLottery:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    G_addSp_noPlist(self.bgLayer, "public/acMidAutumn/acMidAutumn_new_bg.jpg", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5,1), childNum=0})

    local paramTb = {}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-45, G_SH-180), 3, "midautumn_lottery_rule",{touchNum=8,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=1})

    local timeWordLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-155), getlocal("activity_timeLabel"), G_getLS(22,18), 500, {anchorCcp=ccp(0.5,1), childNum=5, lbType="center", lbTypeV="top", fColor=G_subTitleColor})
    G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_getPy(timeWordLb)-G_getH(timeWordLb)), acMidAutumnVoApi:getTimeStr(), G_getLS(22,18), 500, {anchorCcp=ccp(0.5,1), childNum=5, lbType="center", lbTypeV="top"})

    local btnMenu = CCMenu:create()
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(btnMenu)

    local function rewardRecordsHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            self:recordHandler()
        elseif tag == 12 then
            local rwdList = acMidAutumnVoApi:getRewardShowList()
            G_showReward5(self.layerNum+1, CCSizeMake(540, 600), nil, rwdList, getlocal("ac_zbjlds_rewardDisplay"), 4, {noFormat=true, showProNum=true})
        end
    end

    local recordItem=GetButtonItem6("adj_icon_record.png",rewardRecordsHandler)
    recordItem:setPosition(G_SW-45,G_SH-335)
    btnMenu:addChild(recordItem)
    recordItem:setTag(11)

    local rewardItem=GetButtonItem6("adj_icon_rewardPreview.png",rewardRecordsHandler)
    rewardItem:setPosition(G_SW-45,G_SH-255)
    btnMenu:addChild(rewardItem)
    rewardItem:setTag(12)

    local pointItem = acMidAutumnVoApi:getScoreItem(acMidAutumnVoApi:getBlessPoint())
    local pointSp = G_addItem(self.bgLayer, self.layerNum, ccp(260,G_SH-80-761), 35, pointItem, {anchorCcp=ccp(0.5,0.5),touchNum=6,isShowNum=false,isNoBg=true})

    local blessPointLb=G_addWrapLb(self.bgLayer, ccp(275, G_getPy(pointSp)), acMidAutumnVoApi:getBlessPoint(), 20, 135,{anchorCcp=ccp(0,0.5),lbType="center",lbTypeV="center",childNum=1})
    self.blessPointLb=blessPointLb

    self:initLayer()

    local function callback()
        self:initMiniRank()
    end
    acMidAutumnVoApi:midAutumnRequest(7,nil,callback)

    return self.bgLayer
end

function acMidAutumnLottery:initMiniRank()
    
    if self.parent and self.parent.checkCanRefresh and self.parent:checkCanRefresh() == true then
    else
        do return end
    end

    if G_isNull(self.miniRankBgSp) == false then
        self.miniRankBgSp:removeFromParentAndCleanup(true)
        self.miniRankBgSp = nil    
    end

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        acMidAutumnVoApi:showRankDialog(self.layerNum+1)
    end

    self.miniRankBgSp = G_addSp(self.bgLayer, ccp(15, G_SH-215), "acMidAutumn_new_rankBg.png", {noTouch=true, anchorCcp=ccp(0, 1), childNum=10})
    local touchSp = G_addScale9Sp(self.miniRankBgSp, ccp(G_getW(self.miniRankBgSp)/2,G_getH(self.miniRankBgSp)/2), "BlackBg.png",CCRect(4, 4, 2, 2), CCSizeMake(G_getW(self.miniRankBgSp), G_getH(self.miniRankBgSp)), {anchorCcp=ccp(0.5,0.5), childNum=1, layerNum=self.layerNum, touchNum=6, callFun=clickHandler})
    touchSp:setVisible(false)

    local bgWidth, bgHeight = G_getW(self.miniRankBgSp), G_getH(self.miniRankBgSp)

    local rankCanReward = acMidAutumnVoApi:canRankReward()
    if rankCanReward then
        G_addRedPointSp(self.miniRankBgSp)
    end

    G_addSp(self.miniRankBgSp, ccp(bgWidth-2, bgHeight-20), "acMidAutumn_new_look.png", {noTouch=true, anchorCcp=ccp(1, 0.5), childNum=1})

    G_addWrapLb(self.miniRankBgSp, ccp(85,bgHeight-20), getlocal("acMidAutumn_new_miniRankTitle"), G_getLS(20,16), 170, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local cellHeight = 57
    local posY = bgHeight- 41 - cellHeight/2
    local rankList = acMidAutumnVoApi:getRankList()
    for i = 1, 4, 1 do

        local rankData = rankList[i]

        if rankData == nil then
            G_addWrapLb(self.miniRankBgSp, ccp(bgWidth/2,posY), getlocal("email_zanwu"), G_getLS(20,16), 150, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorWhite})
        else
            local params = {}
            params.posX = 10
            params.headWidth = 50
            params.posY = posY + params.headWidth/2
            params.parent = self.miniRankBgSp
            params.pic = rankData[4] or 201
            params.border = rankData[5] or ""
            params.add = rankData[6] or ""
            G_addPhotoCommon(params)

            local nameLb = G_addWrapLb(self.miniRankBgSp, ccp(75,posY+2), rankData[2], G_getLS(18,15), 115, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom", fColor=G_ColorWhite})

            local pointItem = acMidAutumnVoApi:getScoreItem(rankData[3])
            local pointSp = G_addItem(self.miniRankBgSp, self.layerNum, ccp(G_getPx(nameLb)-2,posY+2), 25, pointItem, {anchorCcp=ccp(0,1),touchNum=1,isShowNum=false,isNoBg=true})

            G_addLb(self.miniRankBgSp, ccp(G_getPx(pointSp)+G_getW(pointSp)*pointSp:getScale()+2,G_getPy(pointSp)-G_getH(pointSp)/2*pointSp:getScale()), FormatNumber(rankData[3]), 18, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="top", fColor=G_ColorEquipGreen})
        end
        
        G_addSp(self.miniRankBgSp, ccp(bgWidth/2, posY-cellHeight/2), "acmidautumn_rankLine.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

        posY = posY - cellHeight
    end

    -- G_addWrapLb(self.miniRankBgSp, ccp(bgWidth/2,18), getlocal("ac_fyjh_miniRankDesc"), G_getLS(20,16), bgWidth-10, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})
end

function acMidAutumnLottery:initLayer()

    self.showList=acMidAutumnVoApi:getRewardShowList()
    self.cellNum=SizeOfTable(self.showList)
    self.blessPropCost=acMidAutumnVoApi:getOnceBlessPropCost()
    self.isEnd=acMidAutumnVoApi:acIsStop()
    self.flick=acMidAutumnVoApi:getFlick()

    local strSize=G_getLS(20, 16)

    local backSprite=CCNode:create()
    backSprite:setContentSize(CCSizeMake(G_SW,G_SH))
    backSprite:setAnchorPoint(ccp(0,0))
    backSprite:setPosition(0,0)
    self.bgLayer:addChild(backSprite,1)
    local bgSize=backSprite:getContentSize()

    local midautumnNode=CCNode:create()
    midautumnNode:setAnchorPoint(ccp(0,0))
    midautumnNode:setContentSize(CCSizeMake(G_SW,G_SH))
    midautumnNode:setPosition(0,0)
    backSprite:addChild(midautumnNode,5)
    self.midautumnNode=midautumnNode
    local midautumnNodeSize=midautumnNode:getContentSize()

    local moonSp=CCSprite:createWithSpriteFrameName("acmidautumn_moon1.png")
    moonSp:setPosition(ccp(self.effectEndPos[1],self.effectEndPos[2]))
    midautumnNode:addChild(moonSp,2)

    local btnMenu = CCMenu:create()
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    midautumnNode:addChild(btnMenu)

    local function onceBlessHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:blessHandler(1)
    end
    local onceBlessBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",onceBlessHandler,nil,getlocal("once_bless"),strSize,11)
    onceBlessBtn:setAnchorPoint(ccp(0.5,0.5))
    onceBlessBtn:setPosition(ccp(bgSize.width/2-150,G_SH-910))
    btnMenu:addChild(onceBlessBtn)

    self.onceBlessBtn=onceBlessBtn

    local function tenBlessHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:blessHandler(2)
    end
    local tenBlessBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",tenBlessHandler,nil,getlocal("ten_bless"),strSize,11)
    tenBlessBtn:setAnchorPoint(ccp(0.5,0.5))
    tenBlessBtn:setPosition(ccp(bgSize.width/2+150,G_SH-910))
    btnMenu:addChild(tenBlessBtn)
    self.tenBlessBtn=tenBlessBtn
    if self.isEnd==true then
        self.onceBlessBtn:setEnabled(false)
        self.tenBlessBtn:setEnabled(false)
    end

    local propCount=SizeOfTable(self.blessPropCost)
    for k,prop in pairs(self.blessPropCost) do
        local function callback()
            --跳转到任务标签
            local function goHandler()
                if self.parent and self.parent.goTaskDialog then
                    self.parent:goTaskDialog()
                end
            end
            propInfoDialog:create(sceneGame,prop,self.layerNum+1,nil,nil,nil,nil,nil,nil,true,nil,nil,nil,nil,getlocal("accessory_get"),goHandler)
        end
        local posX=self.effectPosTb[k][1]
        local posY=self.effectPosTb[k][2]
        local icon,iconScale=G_addItem(self.midautumnNode, self.layerNum, ccp(posX,posY), 100, prop, {anchorCcp=ccp(0.5,0.5),touchNum=6,isShowNum=false,isNoBg=true})

        local numBgSp = G_addSp(self.midautumnNode, ccp(posX+30, posY-40), "acmidautumn_numBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

        local numLb = G_addWrapLb(numBgSp, getCenterPoint(numBgSp), FormatNumber(bagVoApi:getItemNumId(prop.id)), 18, G_getW(numBgSp), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", isBold=true})

        self.costLb[prop.key]=numLb
    end
end

function acMidAutumnLottery:blessHandler(blessType)
    local multiplier
    local num=1
    if tonumber(blessType)==1 then
        multiplier=1
        num=1
    elseif tonumber(blessType)==2 then
        multiplier=acMidAutumnVoApi:getMultiplier()
        num=10
    end
    if multiplier==nil then
        do return end
    end
    local function realLottery(lotteryType,cost,costProp)
        local function callback(lotteryFlag,report,oldHeroList)
            if lotteryFlag==false then
                self:removeForbidLayer()
                do return end
            end
            if report and type(report)=="table" then
                local content={}
                local rewardList = {}
                local msgContent={}
                local heroExistStr=""
                local allPoint=0
                for k,v in pairs(report) do
                    local reward=FormatItem(v[1])[1]
                    local point=tonumber(v[2])
                    allPoint=allPoint+point
                    table.insert(content,{award=reward})
                    table.insert(rewardList, reward)
                    local existStr=""
                    local showStr=""
                    local color=G_ColorWhite

                    if reward.type=="h" then
                        local type,heroIsExist,addNum,newProductOrder=heroVoApi:getNewHeroData(reward,oldHeroList)
                        if heroIsExist==true then
                            if heroVoApi:heroHonorIsOpen()==true and  heroVoApi:getIsHonored(reward.key)==true then
                                existStr=","..getlocal("hero_honor_recruit_honored_hero",{addNum})
                                if addNum and addNum>0 then
                                    local pid=heroCfg.getSkillItem
                                    local id=(tonumber(pid) or tonumber(RemoveFirstChar(pid)))
                                    bagVoApi:addBag(id,addNum)
                                end
                            else
                                if newProductOrder then
                                    existStr=","..getlocal("hero_breakthrough_desc",{newProductOrder})
                                else
                                    existStr=","..getlocal("alreadyHasDesc",{addNum})
                                end
                            end
                            heroExistStr=getlocal("congratulationsGet",{reward.name})..existStr
                        elseif heroIsExist==false then
                            local vo=heroVo:new()
                            vo.hid=reward.key
                            vo.level=1
                            vo.points=0
                            vo.productOrder=reward.num
                            vo.skill={}
                            table.insert(oldHeroList,vo)
                            -- heroVoApi:getNewHeroChat(reward.key)
                            if vo.productOrder and vo.productOrder>=2 then
                                local star=heroVoApi:getHeroStars(vo.productOrder)
                                local name=heroVoApi:getHeroName(vo.hid)
                                local message={key="activity_mjpy_notice",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),getlocal("activity_mingjiangpeiyang_title"),star,name}}
                                chatVoApi:sendSystemMessage(message)
                            end
                        end
                        showStr=getlocal("congratulationsGet",{reward.name})..existStr
                        color=G_ColorYellowPro
                    else
                        showStr=getlocal("congratulationsGet",{reward.name .. "*" .. FormatNumber(reward.num)})
                    end
                    showStr=showStr.."，"..getlocal("midautumn_lottery_bless_prompt2",{point})
                    table.insert(msgContent,{showStr,color})
                    G_addPlayerAward(reward.type,reward.key,reward.id,reward.num,nil,true)
                end

                if allPoint > 0 then
                    local propItem = acMidAutumnVoApi:getScoreItem(allPoint)
                    if propItem then
                        table.insert(rewardList, 1, propItem)
                    end
                end

                if cost and tonumber(cost)>0 then
                    playerVoApi:setValue("gems",playerVoApi:getGems()-tonumber(cost))
                end
                if costProp then
                    for k,v in pairs(costProp) do
                        bagVoApi:useItemNumId(v.propId,v.cost)
                    end
                end
                local function showRewards()

                    G_showRewardTip(rewardList,true,nil,nil,nil,self.bgLayer)

                    -- require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"    
                    -- local titleStr=getlocal("once_bless")..getlocal("award")
                    -- if lotteryType==1 then
                    --     local rewardPromptStr=getlocal("midautumn_lottery_bless_prompt",{allPoint})
                    --     local dialogH=390
                    --     local rewardCount=SizeOfTable(content)
                    --     dialogH=dialogH+(math.floor(rewardCount/3)+1)*120
                    --     if heroExistStr and heroExistStr~="" then
                    --         dialogH=dialogH+80
                    --     end
                    --     acMingjiangpeiyangSmallDialog:showGetRewardItemsDialog("TankInforPanel.png",CCSizeMake(550,dialogH),CCRect(130,50,1,1),titleStr,rewardPromptStr,heroExistStr,content,false,self.layerNum+1,nil,getlocal("confirm"),nil,nil,nil,nil,true,false)
                    -- elseif lotteryType==10 then
                    --     local function confirmHandler()
                    --     end
                    --     acMingjiangpeiyangSmallDialog:showSearchRewardsDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0,0,400,350),CCRect(130,50,1,1),titleStr,content,nil,true,self.layerNum+1,confirmHandler,true,true,nil,nil,nil,msgContent)
                    -- end

                    -- 排名前五的玩家抽完奖刷新排行榜数据
                    local canReward, status, myRank = acMidAutumnVoApi:canRankReward()
                    if myRank and myRank <= 5 then
                        local function callback()
                            self:initMiniRank()
                        end
                        acMidAutumnVoApi:midAutumnRequest(7,nil,callback)
                    end

                    self:removeForbidLayer()
                    self.lotteryCallBack=nil
                    self.actionNode=nil
                end
                self.lotteryCallBack=showRewards
                -- showRewards()
                self:playeLotteryEffect(showRewards)
                self:refresh()
            end
        end
        acMidAutumnVoApi:midAutumnRequest(4,lotteryType,callback)
        local function speedUp()
            self:removeLotteryEffect()
            if self.lotteryCallBack then
                self.lotteryCallBack()
            end
        end
        self:addForbidLayer(speedUp)
    end
    local islack=false
    -- local lackPropStr="" --缺少的道具
    local costGems=0
    local costProp={}
    local propCount=SizeOfTable(self.blessPropCost)
    local nameList = {}
    for k,prop in pairs(self.blessPropCost) do
        local propNum=bagVoApi:getItemNumId(prop.id)
        local costNum=prop.num*multiplier
        local lackNum=costNum-propNum
        if lackNum>0 then
            local nameStr=prop.name
            if prop.type=="c" then
                nameStr=getlocal(prop.name,{lackNum})
            end
            table.insert(nameList, nameStr.." x"..lackNum)
            costGems=costGems+lackNum*propCfg[prop.key].gemCost
            islack=true
            costNum=propNum
        end
        table.insert(costProp,{propId=prop.id,cost=costNum})
    end
    local len = SizeOfTable(nameList)
    if len>0 and islack==true then
        local lackPropStr = ""
        for i=1,len do
            lackPropStr = lackPropStr..nameList[i]..","
        end
        local title=getlocal("dialog_title_prompt")
        local promptStr=getlocal("bless_lack_propStr",{lackPropStr,costGems})
        local function callBack()
            if playerVoApi:getGems()<costGems then
                GemsNotEnoughDialog(nil,nil,costGems-playerVoApi:getGems(),self.layerNum+1,costGems)
                do return end
            else
                realLottery(num,costGems,costProp)
            end
        end
        local lackDialog=smallDialog:new()
        lackDialog:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,title,promptStr,nil,self.layerNum+1)
    else
        realLottery(num,0,costProp)
    end
end

function acMidAutumnLottery:recordHandler()
    local function callback(hasLog,log)
        local function showNoRecord()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
        end
        if hasLog==false or log==nil then
            showNoRecord()
            do return end
        end
        local record={}
        for k,v in pairs(log) do
            local reward=FormatItem(v[1],nil, true)
            local rtype=v[3] or 0
            local colorTb={}
            local desc=getlocal("custom_train")
            if rtype==10 then
                desc=getlocal("ten_bless")
                colorTb={G_ColorYellowPro}
            else
                desc=getlocal("once_bless")
            end
            if v[4] and v[4] > 0 then -- 福气值
                local propItem = acMidAutumnVoApi:getScoreItem(v[4])
                if propItem then
                    table.insert(reward, 1, propItem)
                end
            end
            table.insert(record,{award=reward,time=v[2],desc=desc,colorTb=colorTb})
        end
        local function sortFunc(a,b)
            if a and b and a.time and b.time then
                return tonumber(a.time)>tonumber(b.time)
            end
        end
        table.sort(record,sortFunc)
        local recordCount=SizeOfTable(record)
        if recordCount==0 then
            showNoRecord()
            do return end
        end
        local recordNum=10
        local function confirmHandler()
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
        acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,recordNum)
    end
    acMidAutumnVoApi:midAutumnRequest(5,nil,callback)
end

function acMidAutumnLottery:refresh()
    if self.costLb then
        for k,v in pairs(self.costLb) do
            if G_isNull(v) == false then
                local id=RemoveFirstChar(k)
                local num=bagVoApi:getItemNumId(tonumber(id))
                v:setString("x"..num)
            end
        end
    end
    if G_isNull(self.blessPointLb)==false then
        self.blessPointLb:setString(acMidAutumnVoApi:getBlessPoint())
    end
end

function acMidAutumnLottery:addForbidLayer(touchCallBack)
    local function touch()
       if touchCallBack then
            touchCallBack()
       end
    end
    if self.forbidLayer==nil then
        self.forbidLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
        self.forbidLayer:setTouchPriority(-(self.layerNum-1)*20-8)
        self.forbidLayer:setContentSize(G_VisibleSize)
        self.forbidLayer:setOpacity(0)
        self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
        self.bgLayer:addChild(self.forbidLayer,10);
    end
end

function acMidAutumnLottery:updateUI()
    self:refresh()
end

function acMidAutumnLottery:removeForbidLayer()
    if self.forbidLayer then
        self.forbidLayer:removeFromParentAndCleanup(true)
        self.forbidLayer=nil
    end
end

function acMidAutumnLottery:playeLotteryEffect(endCallback)
    if self.actionNode then
        do return end
    end
    local endX=self.effectEndPos[1]
    local endY=self.effectEndPos[2]
    local lightTime=1
    local actionNodeSize=self.midautumnNode:getContentSize()
    local actionNode=CCNode:create()
    actionNode:setAnchorPoint(ccp(0.5,0.5))
    actionNode:setContentSize(actionNodeSize)
    actionNode:setPosition(ccp(actionNodeSize.width/2,actionNodeSize.height/2))
    actionNode:setTag(1001)
    self.midautumnNode:addChild(actionNode,5)
    self.actionNode=actionNode
    for k,v in pairs(self.blessPropCost) do
        local startX=self.effectPosTb[k][1]
        local startY=self.effectPosTb[k][2]
        local control_x1=self.effectPosTb[k][3]
        local control_y1=self.effectPosTb[k][4]
        local control_x2=self.effectPosTb[k][5]
        local control_y2=self.effectPosTb[k][6]

        local lightSp=CCSprite:createWithSpriteFrameName("acmidautumn_light.png")
        lightSp:setPosition(ccp(startX,startY))
        -- lightSp:setScale(150/lightSp:getContentSize().width)
        actionNode:addChild(lightSp)
        local bezier=ccBezierConfig()
        bezier.controlPoint_1=ccp(control_x1,control_y1)
        bezier.controlPoint_2=ccp(control_x2,control_y2)
        bezier.endPosition=ccp(endX,endY)
        local bezierEffect=CCBezierTo:create(lightTime,bezier)
        local function clearLight()
            if lightSp then
                lightSp:removeFromParentAndCleanup(true)
                lightSp=nil
            end
        end
        local funcCall=CCCallFuncN:create(clearLight)
        local acArrary=CCArray:create()
        local scaleTo=CCScaleTo:create(lightTime,180/lightSp:getContentSize().width)
        local reduceAc=CCScaleTo:create(lightTime,80/lightSp:getContentSize().width)
        local spwanArr=CCArray:create()
        spwanArr:addObject(bezierEffect)
        spwanArr:addObject(reduceAc)
        local swpanAc=CCSpawn:create(spwanArr)
        local delay=CCDelayTime:create(0.5)
        acArrary:addObject(scaleTo)
        acArrary:addObject(delay)
        acArrary:addObject(swpanAc)
        acArrary:addObject(funcCall)
        local acseq=CCSequence:create(acArrary)
        lightSp:runAction(acseq)
    end
    local moonSp
    local haloSp
    local nodeSize=self.midautumnNode:getContentSize()
    local clipper=CCClippingNode:create()
    clipper:setAnchorPoint(ccp(0.5,0.5))
    clipper:setContentSize(CCSizeMake(nodeSize.width,nodeSize.height-20))
    clipper:setPosition(ccp(nodeSize.width/2,nodeSize.height/2+5))
    local stencil=CCDrawNode:getAPolygon(CCSizeMake(nodeSize.width,nodeSize.height-20),1,1)
    clipper:setStencil(stencil)
    actionNode:addChild(clipper,6)
    local function actionEndHandler()
        if endCallback then
            if self.actionNode then
                self.actionNode:removeFromParentAndCleanup(true)
                self.actionNode=nil
            end
            endCallback()
        end
    end
    local function callback()
        if moonSp then
            moonSp:removeFromParentAndCleanup(true)
            moonSp=nil
        end
        if haloSp then
            haloSp:removeFromParentAndCleanup(true)
            haloSp=nil
        end
        if clipper then
            clipper:removeFromParentAndCleanup(true)
            clipper=nil
        end
    end
    local function createMoon()
       moonSp=CCSprite:createWithSpriteFrameName("acmidautumn_moon2.png")
       -- moonSp:setScale(120/moonSp:getContentSize().width)
       moonSp:setPosition(ccp(endX,endY))
       actionNode:addChild(moonSp,8)
    end
    local function playHalo()
        haloSp=CCSprite:createWithSpriteFrameName("acmidautumn_light2.png")
        haloSp:setOpacity(98)
        haloSp:setPosition(ccp(endX,endY-20))
        clipper:addChild(haloSp)

        local acArr1=CCArray:create()
        local scaleTo=CCScaleTo:create(1,15)
        local effect=CCEaseBounceInOut:create(scaleTo)
        local funcCall=CCCallFuncN:create(callback)
        acArr1:addObject(effect)
        acArr1:addObject(funcCall)
        local subseq1=CCSequence:create(acArr1)
        haloSp:runAction(subseq1)
    end
    local acArr=CCArray:create()
    local delay=CCDelayTime:create(2*lightTime+0.5)
    local funcCall1=CCCallFuncN:create(createMoon)
    local funcCall2=CCCallFuncN:create(playHalo)
    local funcCall3=CCCallFuncN:create(actionEndHandler)
    local delay2=CCDelayTime:create(lightTime)

    acArr:addObject(delay)
    acArr:addObject(funcCall1)
    acArr:addObject(funcCall2)
    acArr:addObject(delay2)
    acArr:addObject(funcCall3)
   
    local subseq=CCSequence:create(acArr)
    self.midautumnNode:runAction(subseq)
end

function acMidAutumnLottery:removeLotteryEffect()
    if self.midautumnNode and self.actionNode then
        self.actionNode:stopAllActions()
        self.actionNode:removeFromParentAndCleanup(true)
        self.actionNode=nil
        self.midautumnNode:stopAllActions()
    end
end

function acMidAutumnLottery:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.forbidLayer=nil
    self.showList={}
    self.cellNum=0
    self.cellHeight=110
    self.blessPropCost={}
    self.costLb={}
    self.onceBlessBtn=nil
    self.tenBlessBtn=nil
    self.infoHeight=150
    self.midautumnNode=nil
    self.flick=nil
    self.lotteryCallBack=nil
    self.actionNode=nil

    G_rj("public/acMidAutumn/acMidAutumn_new_bg.jpg")
end

function acMidAutumnLottery:tick()
    local isEnd=acMidAutumnVoApi:acIsStop()
    if isEnd~=self.isEnd and isEnd==true then
        self.isEnd=isEnd
        if self.onceBlessBtn and self.tenBlessBtn then
            self.onceBlessBtn:setEnabled(false)
            self.tenBlessBtn:setEnabled(false)  
        end
    end
end