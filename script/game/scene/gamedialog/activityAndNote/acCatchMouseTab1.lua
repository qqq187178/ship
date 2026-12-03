acCatchMouseTab1=commonDialog:new()

function acCatchMouseTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    G_addFlickerPlist()
    return nc
end 

function acCatchMouseTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initView()
    return self.bgLayer
end

function acCatchMouseTab1:initView()
    self:initShenHe()
    
    self:initCatchMouse()
    self:initMap()
    self:initTrainBtns()
    self:updateUI()

    local vo=acCatchMouseVoApi:getAcVo()
    self:initInfo()
    self:initRewardShow()
end

function acCatchMouseTab1:initMap()
    local function callFun(taIdxTb)
        self:updateTa(taIdxTb)
    end
    self.cmMap=acCatchMouseMap:new()
    self.cmMap:init(self.mapSp,self.layerNum,callFun)
end

-- version1页面顶部的信息（活动时间、描述、i等）
function acCatchMouseTab1:initInfo()
    -- banner
    local sy = G_SH - 80
    local bkgStr = "public/acCatchMouse_banner.jpg"
    local backSprie = G_addSp_noPlist(self.bgLayer, bkgStr, ccp(G_SW*0.5,sy), {anchorCcp=ccp(0.5, 1), childNum=1})

    -- banner上的动画
    local effSp=G_addSp_noPlist(backSprie, "public/acCatchMouse_bannerEff.png", ccp(0, G_getH(backSprie)), {anchorCcp=ccp(0, 1)})
    local fadeOut=CCFadeOut:create(1)
    local fadeIn=CCFadeIn:create(1)
    local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
    local repeatForever=CCRepeatForever:create(seq)
    effSp:runAction(repeatForever)
    G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)

    -- 记录按钮
    local hisStr="adj_icon_record.png"
    local function rewardRecordsHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:recordHandler()
    end
    local recordBtn=GetButtonItem(hisStr,hisStr,hisStr,rewardRecordsHandler,11,nil,nil)
    recordBtn:setAnchorPoint(ccp(0,1))
    local recordMenu=CCMenu:createWithItem(recordBtn)
    recordMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    recordMenu:setPosition(ccp(25,G_SH-165))
    self.bgLayer:addChild(recordMenu,20)

    local recordLb=GetTTFLabelWrap(getlocal("serverwar_point_record"),22,CCSize(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    recordLb:setAnchorPoint(ccp(0.5,1))
    recordLb:setPosition(recordBtn:getContentSize().width*recordBtn:getScale()/2,-5)
    recordLb:setScale(1/recordBtn:getScale())
    recordBtn:addChild(recordLb)

    -- 活动时间
    local fontSize = G_getLS(20, 18)
    local vo = acCatchMouseVoApi:getAcVo()
    local timeLb
    if vo then
        local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
        timeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2, G_SH-160), getlocal("activity_timeLabel").." : "..timeStr, fontSize, 450, {anchorCcp=ccp(0.5, 1), lbType="center", childNum = 2})
    end

    -- 描述
    G_addLabelView(self.bgLayer, self.layerNum, ccp(110, G_SH - 295), CCSizeMake(450, 105), getlocal("ac_catchmouse_desc_tab1"), {fontsize=G_getLS(20,16), lbType="left", childNum=2, verticalTextAlignment=kCCVerticalTextAlignmentTop})

    -- i
    local function touch(tag,object)
        local sd=smallDialog:new()
        
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(595, timeLb:getPositionY() - G_getH(timeLb)/2))
    self.bgLayer:addChild(menuDesc,1)

    local titleY = G_is5x(G_SH - 360, G_SH - 340)

    -- 奖励预览文字背景以及文字
    local awardLbBg = CCSprite:createWithSpriteFrameName("acOrgiasticday_devideLine.png")
    awardLbBg:setAnchorPoint(ccp(0.5, 1))
    awardLbBg:setPosition(ccp(G_VisibleSizeWidth*0.5, titleY))
    self.bgLayer:addChild(awardLbBg, 2)

    local awardLb = GetTTFLabel(getlocal("super_weapon_challenge_reward_preview"),fontSize)
    awardLb:setAnchorPoint(ccp(0.5,0.5))
    awardLb:setPosition(getCenterPoint(awardLbBg))
    awardLbBg:addChild(awardLb)

    -- 黑背景
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_SH-340))
    backSprie:setAnchorPoint(ccp(0, 0))
    backSprie:setPosition(ccp(0, 0))
    self.bgLayer:addChild(backSprie, 1)
end

function acCatchMouseTab1:initRewardShow()
    local tvPosY = G_is5x(G_SH - 510, G_SH - 470)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-70,100),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(35,tvPosY))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv,2)
end

function acCatchMouseTab1:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.report ==nil or #sData.data.report ==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end

            local shehe_rewardData
            local shehe_reward
            if base.harmonyversion==1 then
                shehe_rewardData = G_getShenHeAward(acCatchMouseVoApi.name)
                shehe_reward = FormatItem(shehe_rewardData)[1]
                print(9999999)
                G_dayin(shehe_rewardData)
                G_dayin(shehe_reward)
            end

            local record={}
            if sData.data.report then
                for k,v in pairs(sData.data.report) do
                  if v[3] and v[3]==1 then
                    desc=self.logStr1
                  else
                    desc=self.logStr2
                  end
                  reward={}
                  for m,n in pairs(v[2]) do
                      local rewardInfo=FormatItem(n)[1]
                      if base.harmonyversion==1 and rewardInfo.key==shehe_reward.key then
                          rewardInfo.index=999
                      end
                      table.insert(reward,rewardInfo)
                  end
                  local function sortFunc2(a,b)
                        if a and b and a.index and b.index then
                            return tonumber(a.index)>tonumber(b.index)
                        end
                  end
                  table.sort(reward,sortFunc2)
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
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end
            local function confirmHandler()
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
        end
    end
    socketHelper:catchMouse_getLog(callback)
end

function acCatchMouseTab1:eventHandler(handler,fn,idx,cel)
  self.cellHeght = 90
  local showList=FormatItem(acCatchMouseVoApi:getAcVo().showList,nil,true)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(showList)
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(self.cellHeght+5,self.cellHeght)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local flashNum=acCatchMouseVoApi:getAcVo().flickTb[idx+1]
    local award = showList[idx+1]
    local icon,iconScale
    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    icon,iconScale=G_getItemIcon(award,80,true,self.layerNum,checkTvScroll,self.tv)
    icon:setTouchPriority(-(self.layerNum-1)*20-5)
    icon:setAnchorPoint(ccp(0,0))
    icon:setPosition(10,0)
    cell:addChild(icon)
    G_addRectFlicker2(icon,1/iconScale,1/iconScale,flashNum,"b",nil,10)

    local numLabel=GetTTFLabel("x"..award.num,25)
    numLabel:setAnchorPoint(ccp(1,0))
    numLabel:setPosition(icon:getContentSize().width-10,-5)
    icon:addChild(numLabel,1)
    numLabel:setScale(1/iconScale)
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acCatchMouseTab1:initCatchMouse()
    local posy = G_is5x(170, 90)
    -- if base.harmonyversion==1 then
    --     posy=140
    -- end
    local vo=acCatchMouseVoApi:getAcVo()
    local bkgStr="public/acCatchMouse_map.png"
    if vo.version==2 then
        bkgStr="public/acCatchMouse_map_v2.png"
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local backSprie =CCSprite:create(bkgStr)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    backSprie:setAnchorPoint(ccp(0.5,0))
    backSprie:setPosition(ccp(G_VisibleSizeWidth/2, posy))
    self.bgLayer:addChild(backSprie, 2)
    self.mapSp=backSprie

    local lab1=GetTTFLabel(getlocal("ac_catchmouse_tab1_lab1"),20)
    lab1:setAnchorPoint(ccp(1,1))
    lab1:setPosition(ccp(backSprie:getContentSize().width-10,backSprie:getContentSize().height-6))
    lab1:setColor(G_ColorBlue)
    backSprie:addChild(lab1,11)

    local lab2=GetTTFLabel(getlocal("ac_catchmouse_tab1_lab2",{1,1}),20)
    lab2:setAnchorPoint(ccp(0,0))
    lab2:setPosition(ccp(10,6))
    lab2:setColor(ccc3(246, 220, 3))
    backSprie:addChild(lab2,11)
    self.taLb=lab2

    local shenHedescLb=GetTTFLabel(self.shenheLb,20)
    shenHedescLb:setAnchorPoint(ccp(1,0))
    shenHedescLb:setPosition(ccp(backSprie:getContentSize().width-10,6))
    shenHedescLb:setColor(G_ColorYellowPro)
    backSprie:addChild(shenHedescLb,11)

    if vo.version==2 then
        -- recordBtn:setScale(0.8)

        -- local flagSp2=CCSprite:createWithSpriteFrameName("accm_flag.png")
        -- flagSp2:setAnchorPoint(ccp(0.5,0))
        -- flagSp2:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-180)
        -- self.bgLayer:addChild(flagSp2, 2)

        -- local flagSp1=CCSprite:createWithSpriteFrameName("accm_flag.png")
        -- flagSp1:setAnchorPoint(ccp(1,0))
        -- flagSp1:setPosition(flagSp2:getPositionX()-flagSp2:getContentSize().width*0.5,flagSp2:getPositionY())
        -- self.bgLayer:addChild(flagSp1, 2)

        -- local flagSp3=CCSprite:createWithSpriteFrameName("accm_flag.png")
        -- flagSp3:setAnchorPoint(ccp(0,0))
        -- flagSp3:setPosition(flagSp2:getPositionX()+flagSp2:getContentSize().width*0.5,flagSp2:getPositionY())
        -- self.bgLayer:addChild(flagSp3, 2)
    end
end

function acCatchMouseTab1:updateTa(taIdxTb)
    self.taIdxTb=taIdxTb
    local taNum=SizeOfTable(taIdxTb)
    local vo = acCatchMouseVoApi:getAcVo()
    local costNum = vo.taCostTb[taNum]
    self.taLb:setString(getlocal("ac_catchmouse_tab1_lab2",{taNum,costNum}))
    if self.oneCostLb then
        self.oneCostLb:setString(vo.cost1+costNum)
        self.tenCostLb:setString(vo.cost2+costNum)
    end
end

-- 抽奖按钮
function acCatchMouseTab1:initTrainBtns()
    local vo=acCatchMouseVoApi:getAcVo()
    local taNum=SizeOfTable(self.taIdxTb)
    local costNum = vo.taCostTb[taNum]
    local size=25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage() ~="tw" then
        size=size-5
    end

    local strSize=25
    if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage() =="in" then
        strSize=22
    end

    local btnPosY = G_is5x(35, 0)

    local vo=acCatchMouseVoApi:getAcVo()
    local btnStrTb={"accm_btn1.png","accm_btn2.png","accm_btn3.png","accm_btn4.png"}

    -- 单抽
    local function onceTrainHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:trainHandler(1)
    end
    local oneTrainBtn=GetButtonItem(btnStrTb[1],btnStrTb[2],btnStrTb[1],onceTrainHandler,nil,self.btnLab1,strSize,11)
    oneTrainBtn:setAnchorPoint(ccp(0.5,0))
    local oneTrainMenu=CCMenu:createWithItem(oneTrainBtn)
    oneTrainMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    oneTrainMenu:setPosition(ccp(G_VisibleSizeWidth*0.25,btnPosY))
    self.bgLayer:addChild(oneTrainMenu, 2)
    self.oneTrainBtn=oneTrainBtn

    local oneCostNode=CCNode:create()
    oneCostNode:setAnchorPoint(ccp(0.5,0))
    oneTrainBtn:addChild(oneCostNode)
    self.oneCostNode=oneCostNode
    local oneCostLb=GetTTFLabel(vo.cost1+costNum,25)
    oneCostLb:setAnchorPoint(ccp(0,0))
    oneCostLb:setColor(G_ColorYellowPro)
    oneCostNode:addChild(oneCostLb)
    self.oneCostLb=oneCostLb
    local oneGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(0,0))
    oneCostNode:addChild(oneGemsSp)
    local lbWidth=oneCostLb:getContentSize().width+oneGemsSp:getContentSize().width
    oneCostNode:setContentSize(CCSizeMake(lbWidth,1))
    oneCostLb:setPosition(ccp(0,0))
    oneGemsSp:setPosition(ccp(oneCostLb:getContentSize().width+8,0))
    oneCostNode:setPosition(ccp(oneTrainBtn:getContentSize().width/2,oneTrainBtn:getContentSize().height))

    -- 10连抽
    local function tenTrainHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:trainHandler(2)
    end
    local tenTrainBtn=GetButtonItem(btnStrTb[3],btnStrTb[4],btnStrTb[3],tenTrainHandler,nil,self.btnLab2,strSize,11)
    tenTrainBtn:setAnchorPoint(ccp(0.5,0))
    local tenTrainMenu=CCMenu:createWithItem(tenTrainBtn)
    tenTrainMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    tenTrainMenu:setPosition(ccp(G_VisibleSizeWidth*0.75,btnPosY))
    self.bgLayer:addChild(tenTrainMenu, 2)
    self.tenTrainBtn=tenTrainBtn

    local tenCostNode=CCNode:create()
    tenCostNode:setAnchorPoint(ccp(0.5,0))
    tenTrainBtn:addChild(tenCostNode)
    local tenCostLb=GetTTFLabel(vo.cost2+costNum,25)
    tenCostLb:setAnchorPoint(ccp(0,0))
    tenCostLb:setColor(G_ColorYellowPro)
    tenCostNode:addChild(tenCostLb)
    self.tenCostLb=tenCostLb
    local tenGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(0,0))
    tenCostNode:addChild(tenGemsSp)
    local lbWidth=tenCostLb:getContentSize().width+tenGemsSp:getContentSize().width
    tenCostNode:setContentSize(CCSizeMake(lbWidth,1))
    tenCostLb:setPosition(ccp(0,0))
    tenGemsSp:setPosition(ccp(tenCostLb:getContentSize().width+5,0))
    tenCostNode:setPosition(ccp(tenTrainBtn:getContentSize().width/2,tenTrainBtn:getContentSize().height))
end

function acCatchMouseTab1:trainHandler(trainType)
    local cost
    local vo=acCatchMouseVoApi:getAcVo()
    local isFree=acCatchMouseVoApi:isFree()
    if tonumber(trainType)==1 then
        cost=vo.cost1
    elseif tonumber(trainType)==2 then
        cost=vo.cost2
    end

    local taNum=SizeOfTable(self.taIdxTb)
    local costNum = vo.taCostTb[taNum]
    cost=cost+costNum

    if playerVoApi:getGems()<cost and isFree==false then
        GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost)
        return
    end
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then 
              local content={}
                if isFree==false then
                    local playerGem=playerVoApi:getGems()
                    playerGem=playerGem - cost
                    playerVoApi:setGems(playerGem)
                end

              local bottomStr=""
              if base.harmonyversion==1 and sData.data.catchmouse and sData.data.catchmouse.hReward then
                  local rd=FormatItem(sData.data.catchmouse.hReward[1])[1]
                  G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                  bottomStr=getlocal("sh_activity_equipSearch_buy_award",{rd.name,rd.num})
              end

              if sData.data.reward then
                  for k,v in pairs(sData.data.reward) do
                    local awardTb=FormatItem(v) or {}
                    local reward=awardTb[1]
                    table.insert(content,{award=reward})
                    G_addPlayerAward(reward.type,reward.key,reward.id,reward.num,nil,true)
              end

                local vo=acCatchMouseVoApi:getAcVo()
                if vo and vo.t then
                    vo.t=G_getWeeTs(base.serverTime)
                end  
                self:updateUI()
                  
                  self.content=content
                  self.bottomStr=bottomStr
                  self:startEffs(sData.data.attacklog)
              end
        else
            self:removeForbidLayer()
        end
    end
    local chouNum=1
    if trainType==2 then
        chouNum=10
    end
    local freeNum=0
    if isFree==true then
        freeNum=1
    end
    self:addForbidLayer()
    socketHelper:catchMouse_fight(chouNum,freeNum,self.taIdxTb,callback)

    --====================
    -- local vo=acCatchMouseVoApi:getAcVo()
    -- local fightData={}
    -- for i=1,1 do
    --     local dtb={}
    --     dtb.rodeType=math.random(1,3)
    --     dtb.type=math.random(1,5)
    --     dtb.delay=tonumber(vo.dealy)*i
    --     dtb.hpMax=vo.mouseHpTb[dtb.type]
    --     dtb.attNumTb=vo.attNumTb
    --     local loseHpTb={1,1,1,1,1,2,2,2,2,2,0,0,0,1,1,1,-1}-- -1死亡 0未被攻击 1普通攻击 2暴击
    --     dtb.loseHpTb=loseHpTb
    --     fightData[i]=dtb
    -- end
    -- self:startEffs(fightData)
end

function acCatchMouseTab1:startEffs(fightData)
    self.isRun=true
    local vo=acCatchMouseVoApi:getAcVo()
    local fightInfo={}
    for k,v in pairs(fightData) do
        local dtb={}
        dtb.rodeType=v.r
        dtb.type=v.t
        dtb.delay=tonumber(vo.dealy)*k
        dtb.hpMax=vo.mouseHpTb[dtb.type]
        dtb.attNumTb=vo.attNumTb
        dtb.loseHpTb=v.l
        fightInfo[k]=dtb
    end
    self.cmMap:fight(fightInfo,self.mapSp)
end

function acCatchMouseTab1:overEffs()
    self.isRun=false
    self.cmMap:dispose()
    self:removeForbidLayer()
end

function acCatchMouseTab1:stopEffs()
    self:overEffs()
    self:showReward()
end

function acCatchMouseTab1:showReward()
    for k,v in pairs(self.content) do
        if v and v.award and v.award.key=="p4708" then
            local shwoMessage = getlocal("ac_catchmouse_tab1_award_tips",{G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),v.award.name})
            chatVoApi:sendSystemMessage(shwoMessage)
        end
    end
    local function confirmHandler()
    end
    require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
    acMingjiangpeiyangSmallDialog:showSearchRewardsDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_chunjiepansheng_getReward"),self.content,nil,true,self.layerNum+1,confirmHandler,true,true,nil,true,nil,nil,nil,nil,nil,nil,nil,nil,nil,self.bottomStr)
    -- G_showRewardTip(self.content,true,false,self.bottomStr)
end

function acCatchMouseTab1:addForbidLayer()
    local function touch()
        self:stopEffs()
    end
    if self.forbidLayer==nil then
        self.forbidLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
        self.forbidLayer:setTouchPriority(-(self.layerNum-1)*20-8)
        self.forbidLayer:setContentSize(G_VisibleSize)
        self.forbidLayer:setOpacity(0)
        self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
        self.bgLayer:addChild(self.forbidLayer,10);
    else
        self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
    end
end

function acCatchMouseTab1:removeForbidLayer()
    if self.forbidLayer then
        self.forbidLayer:setPosition(ccp(9999,0))
    end
end

function acCatchMouseTab1:initShenHe()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acCatchMouseVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_active_Tankjianianhua_btnLab",{1})
        self.btnLab2=getlocal("sh_active_Tankjianianhua_btnLab",{10})
        self.shenheLb=getlocal("sh_ac_CatchMouse_desc",{reward.name})
        self.logStr1=getlocal("sh_active_Tankjianianhua_btnLab",{1})
        self.logStr2=getlocal("sh_active_Tankjianianhua_btnLab",{10})
        self.tabStr={"",getlocal("sh_ac_CatchMouse_tab1_info5"),"\n",getlocal("sh_ac_CatchMouse_tab1_info4"),"\n",getlocal("sh_ac_CatchMouse_tab1_info3",{reward.name}),"\n",getlocal("sh_ac_CatchMouse_tab1_info2",{reward.name}),"\n",getlocal("sh_ac_CatchMouse_tab1_info1",{reward.name})}
    else
        self.btnLab1=getlocal("ac_CatchMouse_tab1_btn1",{1})
        self.btnLab2=getlocal("ac_CatchMouse_tab1_btn2",{10})
        self.logStr1=getlocal("ac_CatchMouse_tab1_btn1",{1})
        self.logStr2=getlocal("ac_CatchMouse_tab1_btn2",{10})
        self.shenheLb=""
        self.tabStr={"",getlocal("ac_CatchMouse_tab1_info4"),"\n",getlocal("ac_CatchMouse_tab1_info3"),"\n",getlocal("ac_CatchMouse_tab1_info2"),"\n",getlocal("ac_CatchMouse_tab1_info1")}
    end
end

function acCatchMouseTab1:fastTick()
    if self.isRun and self.cmMap then
        self.cmMap:fastTick()
        if self.cmMap:isOver()==true then
            self:stopEffs()
        end
    end
end

function acCatchMouseTab1:resetTaSelect()
    self.cmMap:resetTaSelect()
end

function acCatchMouseTab1:updateUI()
    self.isPlaying=false
    if self.oneTrainBtn and self.tenTrainBtn then
        if acCatchMouseVoApi:isFree() then
            tolua.cast(self.oneTrainBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
            if self.oneCostNode then
                self.oneCostNode:setVisible(false)
            end
            self.tenTrainBtn:setEnabled(false)
        else
            tolua.cast(self.oneTrainBtn:getChildByTag(11),"CCLabelTTF"):setString(self.btnLab1)
            if self.oneCostNode then
                self.oneCostNode:setVisible(true)
            end
            self.tenTrainBtn:setEnabled(true)
        end
    end
    
end

function acCatchMouseTab1:dispose()
    G_removeFlickerPlist()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
