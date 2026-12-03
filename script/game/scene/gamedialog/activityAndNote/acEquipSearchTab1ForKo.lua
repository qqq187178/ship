acEquipSearchTab1ForKo={}

function acEquipSearchTab1ForKo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	
    self.layerNum=nil
    self.selectedTabIndex=nil
    self.acEquipSearchDialog=nil

    self.bgLayer=nil
    self.onceBtn=nil
    self.tenBtn=nil
    self.flicker=nil
    self.spSize=100
    self.spTab={}
    self.descLb=nil

    self.radar = nil --雷达图片
    self.radarSearch = nil -- 雷达扫描图片
    self.showIconTable = nil --展示的奖励图标
    self.posArr = nil
    self.posClone = nil
    self.noAction = nil -- 当前没有动画在播放（页面进行切换时有用）
    self.actionForShowReward = nil --当前没有为了显示奖励正在进行的动画
    self.lastSelectPos = nil--最近一次选中的坐标


    self.btnLab1=""
    self.btnLab2=""
    self.getRewardTitle=""
    self.infoTb={}
    self.isV=true

    return nc
end

function acEquipSearchTab1ForKo:init(layerNum,selectedTabIndex,acEquipSearchDialog)
    self.layerNum=layerNum
    self.selectedTabIndex=selectedTabIndex
    self.acEquipSearchDialog=acEquipSearchDialog
    self.bgLayer=CCLayer:create()
    self:initShenHe()
    self:initDesc()
    self:initRadar()
    self:initSearch()
    self:initRewardandReport()
    self.noAction = nil
    return self.bgLayer
end
function acEquipSearchTab1ForKo:initRewardandReport( )

   
  
  local function touchReward()

    if G_checkClickEnable()==false then
        do
            return
        end
    else
        base.setWaitTime=G_getCurDeviceMillTime()
    end

    --显示奖励预览
    local function showRewardSmallDialog()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acEquipSearchAwardSmallDialog"
        local sd=acEquipSearchAwardSmallDialog:new()
        sd:init(true,true,self.layerNum+1,getlocal("super_weapon_challenge_reward_preview"),"TankInforPanel.png",CCSizeMake(600,800),CCRect(130, 50, 1, 1),nil,nil,nil,nil)
    end
      -- G_showReward()
      if acEquipSearchVoApi:getEquipSearchPool() == nil then
            local function equipsearchListCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData then
                    if sData.data and sData.data.equipSearch and sData.data.equipSearch.pool then
                        acEquipSearchVoApi:setEquipSearchPool(sData.data.equipSearch.pool)
                        showRewardSmallDialog()
                    end
                end
            end
            socketHelper:activeEquipsearch(4,equipsearchListCallback)
      else
        showRewardSmallDialog()
      end
  end

  local awardBtn=GetButtonItem("main_ui_activity.png","main_ui_activity.png","main_ui_activity.png",touchReward,nil,"",25,11)
  awardBtn:setAnchorPoint(ccp(1,0))
  local awardMenu=CCMenu:createWithItem(awardBtn)
  awardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
  awardMenu:setPosition(ccp(G_VisibleSizeWidth-50,245))
  self.bgLayer:addChild(awardMenu,6)
  awardBtn:setScale(0.8)

  local giftSize=20
  local lastLb=GetTTFLabel(getlocal("super_weapon_challenge_reward_preview"),giftSize)
  lastLb:setAnchorPoint(ccp(0.5,0))
  lastLb:setPosition(ccp(awardMenu:getPositionX()-awardBtn:getContentSize().width*0.5+14,awardMenu:getPositionY()-10))
  lastLb:setColor(G_ColorYellow)
  self.bgLayer:addChild(lastLb)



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
    local recordBtn=GetButtonItem("acCollect_history.png","acCollect_history.png","acCollect_history.png",rewardRecordsHandler,11,nil,nil)
    recordBtn:setScale(0.8)
    recordBtn:setAnchorPoint(ccp(0,0))
    local recordMenu=CCMenu:createWithItem(recordBtn)
    -- recordMenu:setAnchorPoint(ccp(0,0))
    recordMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    recordMenu:setPosition(ccp(30,250))
    self.bgLayer:addChild(recordMenu)
    local recordLb=GetTTFLabelWrap(getlocal("serverwar_point_record"),20,CCSize(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    recordLb:setAnchorPoint(ccp(0.5,1))
    recordLb:setPosition(recordBtn:getContentSize().width*recordBtn:getScale()/2+5,5)
    recordLb:setScale(1/recordBtn:getScale())
    recordBtn:addChild(recordLb)

end

function acEquipSearchTab1ForKo:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.rewardlog ==nil or #sData.data.rewardlog ==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end

            local record={}
            if sData.data.rewardlog then
                for k,v in pairs(sData.data.rewardlog) do
                  if v[3] and v[3]==1 then
                    desc=self.logStr1
                  else
                    desc=self.logStr2
                  end
                  reward={}
                  if v[4] then
                    table.insert(reward,FormatItem(v[4][1])[1])
                  end
                  for m,n in pairs(v[2]) do
                      if n.se then
                        n.se2=n.se
                        n.se=nil
                      end
                      table.insert(reward,FormatItem(n)[1])
                  end
                  local colorTb={nil,G_ColorYellowPro,nil}
                  local nowPoint = v[5] or 0
                  local addStr = getlocal("ac_collect_tab1_tips",{nowPoint})
                  table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb,addStr=addStr})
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
            acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10,true)
        end
    end
    socketHelper:activeEquipsearch(5,callback) 
end

function acEquipSearchTab1ForKo:initDesc()
    local capInSet = CCRect(40, 40, 10, 10)
    local function bgClick(hd,fn,idx)
    end
    local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,bgClick)
    titleBg:setContentSize(CCSizeMake(G_VisibleSize.width-40,80))
    titleBg:setAnchorPoint(ccp(0,0))
    titleBg:setPosition(ccp(20,G_VisibleSize.height-85-80-80))
    self.bgLayer:addChild(titleBg,1)

    local descStr
    if acEquipSearchVoApi:acIsStop()==true then
        descStr=getlocal("activity_equipSearch_time_end")
    else
        descStr=acEquipSearchVoApi:getTimeStr()
        descStr2=acEquipSearchVoApi:getRewardTimeStr( )
    end
    if acEquipSearchVoApi:acIsStop()==true then
        self.descLb=GetTTFLabelWrap(descStr,25,CCSizeMake(titleBg:getContentSize().width-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        self.descLb:setAnchorPoint(ccp(0,0.5))
        self.descLb:setPosition(ccp(15,titleBg:getContentSize().height/2))
        titleBg:addChild(self.descLb,2)
    else
        local moveBgStarStr = G_LabelRollView(CCSizeMake(titleBg:getContentSize().width-100,titleBg:getContentSize().height-10),descStr,25,kCCTextAlignmentLeft,G_ColorGreen,nil,descStr2,G_ColorYellowPro,2,2,2,nil)
        moveBgStarStr:setAnchorPoint(ccp(0,0))
        moveBgStarStr:setPosition(ccp(20,5))
        titleBg:addChild(moveBgStarStr,2)
    end
    local function onClickDesc()
         local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.infoTb,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local scale=0.8
    local descBtnItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",onClickDesc)
    descBtnItem:setAnchorPoint(ccp(0.5,0.5))
    descBtnItem:setScale(scale)
    local descBtn=CCMenu:createWithItem(descBtnItem)
    descBtn:setAnchorPoint(ccp(0.5,0.5))
    descBtn:setPosition(ccp(titleBg:getContentSize().width-descBtnItem:getContentSize().width*scale/2-10,titleBg:getContentSize().height/2))
    descBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    titleBg:addChild(descBtn,2)

    local acVo = acEquipSearchVoApi:getAcVo()
    local tNum=acVo.point or 0
    self.collectLb=GetTTFLabel(getlocal("ac_collect_tab2_tips",{tNum}),25)
    self.collectLb:setAnchorPoint(ccp(0,1))
    self.collectLb:setPosition(ccp(30,self.bgLayer:getContentSize().height-260))
    self.collectLb:setColor(G_ColorGreenNew)
    self.bgLayer:addChild(self.collectLb,10)

end

function acEquipSearchTab1ForKo:initRadar()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.radar = CCSprite:create("boatImage/mainUi/activity/equipsearchForKobg.jpg")
    self.radarSearch = CCSprite:create("boatImage/mainUi/activity/equipsearchForKomove.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    local radarH = 27 + 180 + (G_VisibleSize.height-85-80-80 - 27 - 180)/2--G_VisibleSize.height-85-80-80是上部分描述的坐标，17是下部分的坐标，180是下部分的高度
    self.bgLayer:addChild(self.radar)
    self.radar:setAnchorPoint(ccp(1,0.5))
    self.radar:setPosition(self.bgLayer:getContentSize().width - 22, radarH)--226 + backBgHeight/2

    self.radar:addChild(self.radarSearch)
    self.radarSearch:setAnchorPoint(ccp(1,0.5))
    self.radarSearch:setOpacity(100)
    self.radarSearch:setPosition(self.radar:getContentSize().width/2-17,self.radar:getContentSize().height/2 - 5)
    self:setFadeAction(true,4)

    self.showIconTable = {}
    self.posArr = {ccp(163,163),ccp(263,163),ccp(363,163),ccp(163,263),ccp(263,263),ccp(363,263),ccp(163,363),ccp(263,363),ccp(363,363)}
    self.posClone = G_clone(self.posArr)

    self:createIconForAward()
end

function acEquipSearchTab1ForKo:createIconForAward()

    -- local cfg=acEquipSearchVoApi:getEquipSearchCfg()
    local awardPool=acEquipSearchVoApi:getEquipSearchPool() or {}
    local poolClone = G_clone(awardPool)
    
    local function nilFunc()
    end

    local function createIcon()
        if SizeOfTable(poolClone) == 0 then
            poolClone = G_clone(awardPool)
        end
        if SizeOfTable(self.posClone) == 0 then
            self.posClone = G_clone(self.posArr)
            if self.lastSelectPos then
                for k,v in pairs(self.posClone) do
                    if v.x == self.lastSelectPos.x and v.y == self.lastSelectPos.y then
                        table.remove(self.posClone,k)
                        break
                    end
                end
            end
        end
        local select=math.random(1,SizeOfTable(poolClone))
        local selectPos=math.random(1,SizeOfTable(self.posClone))
        local award = table.remove(poolClone, select)
        if award then
            local icon
            local aid=award.aid
            local itemType=award.type
            local index = award.index
            local isHad = false
            if self.showIconTable and self.showIconTable[index] then
                for k,v in pairs(self.showIconTable[index]) do
                    local theIcon = tolua.cast(v,"CCSprite")
                    if theIcon and theIcon:isVisible()==false and theIcon.canUse and theIcon.canUse == true then
                        icon = theIcon
                        icon:setVisible(true)
                        icon["canUse"] = nil
                        isHad = true
                        break
                    end
                end                
            end

            if isHad == false then
                local eType=string.sub(aid,1,1)
                if eType=="a" then
                    icon=accessoryVoApi:getAccessoryIcon(aid,80,100,nil)
                elseif eType=="f" then
                    icon=accessoryVoApi:getFragmentIcon(aid,80,100,nil)
                elseif eType=="p" then
                    local pic
                    if itemType and itemType=="p" then
                        pic=propCfg[aid].icon 
                        icon2=LuaCCSprite:createWithSpriteFrameName(pic,nilFunc)
                        icon2:setAnchorPoint(ccp(0.5,0.5))
                        icon2:setPosition(40,38)
                        icon2:setScale(0.8)
                        icon=LuaCCSprite:createWithSpriteFrameName(propCfg[aid].iconbg,nilFunc)
                        icon:addChild(icon2)

                        if(propCfg[aid].composeGetProp~=nil)then
                            local fragmentSp = CCSprite:createWithSpriteFrameName("alienWeapon_fragmentIcon.png")
                            fragmentSp:setAnchorPoint(ccp(0,1))
                            fragmentSp:setPosition(ccp(5,icon:getContentSize().height-5))
                            icon:addChild(fragmentSp)
                            fragmentSp:setScale(0.6)
                        end

                        if propCfg[aid].iconsg ~= nil then
                            local addSp = CCSprite:createWithSpriteFrameName(propCfg[aid].iconsg)
                            if addSp then
                                addSp:setAnchorPoint(ccp(0.5,0.5))
                                addSp:setPosition(getCenterPoint(icon))
                                icon:addChild(addSp)
                            end
                        end
                    else
                        pic=accessoryCfg.propCfg[aid].icon 
                        icon=LuaCCSprite:createWithSpriteFrameName(pic,nilFunc)
                    end
                    
                end
                icon:setAnchorPoint(ccp(0.5,0.5))
                self.radar:addChild(icon)
                if  self.showIconTable[index] == nil then
                    self.showIconTable[index] = {}
                end
                table.insert(self.showIconTable[index],icon)
            end
            icon:setScale(0.4)
            local scaleBig = CCScaleTo:create(0.5,1)
            local scaleSmall = CCScaleTo:create(0.5,0.4)
            local delayT = CCDelayTime:create(math.random(1,4) * 0.1)
            local function clearIcon()
                icon:setVisible(false)            
            end

            local function createNew()
                icon:stopAllActions()
                icon["canUse"] = true
                createIcon()
            end

            local clearFun = CCCallFuncN:create(clearIcon)
            local createFun = CCCallFuncN:create(createNew)
            local acArr = CCArray:create()
            acArr:addObject(scaleBig)
            acArr:addObject(scaleSmall)
            acArr:addObject(clearFun)
            acArr:addObject(delayT)
            acArr:addObject(createFun)
            local seq = CCSequence:create(acArr)
            local thePos = table.remove(self.posClone, selectPos)
            self.lastSelectPos = thePos
            local rx = math.random(1,10)
            if rx > 5 then
                rx = rx - 10
            end
            local ry = math.random(1,10)
            if ry > 5 then
                ry = ry - 10
            end
            icon:setPosition(thePos.x+rx, self.radar:getContentSize().height - thePos.y +ry)
            icon:runAction(seq)
        end
    end
    local createFun1 = CCCallFuncN:create(createIcon)
    local delayTime1 = CCDelayTime:create(0.9)
    local createFun2 = CCCallFuncN:create(createIcon)
    local delayTime2 = CCDelayTime:create(0.9)
    local createFun3 = CCCallFuncN:create(createIcon)
    local acArr = CCArray:create()
    acArr:addObject(createFun1)
    acArr:addObject(delayTime1)
    acArr:addObject(createFun2)
    acArr:addObject(delayTime2)
    acArr:addObject(createFun3)
    local radarSeq = CCSequence:create(acArr)
    self.radar:runAction(radarSeq)
end


function acEquipSearchTab1ForKo:showGetReward(awardIdx)
    if SizeOfTable(self.posClone) == 0 then
        self.posClone = G_clone(self.posArr)
        if self.lastSelectPos then
            for k,v in pairs(self.posClone) do
                if v.x == self.lastSelectPos.x and v.y == self.lastSelectPos.y then
                    table.remove(self.posClone,k)
                    break
                end
            end
        end
    end
    local selectPos=math.random(1,SizeOfTable(self.posClone))
    if awardIdx and awardIdx > 0 then
        local icon
        local isHad = false
        if self.showIconTable and self.showIconTable[index] then
            for k,v in pairs(self.showIconTable[index]) do
                local theIcon = tolua.cast(v,"CCSprite")
                if theIcon and theIcon:isVisible()==false and theIcon.canUse and theIcon.canUse == true then
                    icon = theIcon
                    icon:setVisible(true)
                    icon["canUse"] = nil
                    isHad = true
                    break
                end
            end                
        end

        if isHad == false then
            -- local cfg=acEquipSearchVoApi:getEquipSearchCfg()
            local awardPool=acEquipSearchVoApi:getEquipSearchPool() or {}
            local aid
            local itemType
            for k,v in pairs(awardPool) do
                if v and v.index == awardIdx then
                     aid = v.aid
                     itemType=v.type
                end
            end
            local function nilFunc()
            end
            if aid then
                local eType=string.sub(aid,1,1)
                if eType=="a" then
                    icon=accessoryVoApi:getAccessoryIcon(aid,80,100,nil)
                elseif eType=="f" then
                    icon=accessoryVoApi:getFragmentIcon(aid,80,100,nil)
                elseif eType=="p" then
                    local pic
                    if itemType and itemType=="p" then
                        pic=propCfg[aid].icon 
                        icon2=LuaCCSprite:createWithSpriteFrameName(pic,nilFunc)
                        icon2:setAnchorPoint(ccp(0.5,0.5))
                        icon2:setPosition(40,38)
                        icon2:setScale(0.8)
                        icon=LuaCCSprite:createWithSpriteFrameName(propCfg[aid].iconbg,nilFunc)
                        icon:addChild(icon2)

                        if(propCfg[aid].composeGetProp~=nil)then
                            local fragmentSp = CCSprite:createWithSpriteFrameName("alienWeapon_fragmentIcon.png")
                            fragmentSp:setAnchorPoint(ccp(0,1))
                            fragmentSp:setPosition(ccp(5,icon:getContentSize().height-5))
                            icon:addChild(fragmentSp)
                            fragmentSp:setScale(0.6)
                        end

                        if propCfg[aid].iconsg ~= nil then
                            local addSp = CCSprite:createWithSpriteFrameName(propCfg[aid].iconsg)
                            if addSp then
                                addSp:setAnchorPoint(ccp(0.5,0.5))
                                addSp:setPosition(getCenterPoint(icon))
                                icon:addChild(addSp)
                            end
                        end
                    else
                        pic=accessoryCfg.propCfg[aid].icon 
                        icon=LuaCCSprite:createWithSpriteFrameName(pic,nilFunc)
                    end
                end
                icon:setAnchorPoint(ccp(0.5,0.5))
                self.radar:addChild(icon)
                if  self.showIconTable[awardIdx] == nil then
                    self.showIconTable[awardIdx] = {}
                end
                table.insert(self.showIconTable[awardIdx],icon)
            end
        end
        if icon then
            icon:setScale(0.4)
            local scaleBig = CCScaleTo:create(0.5,1)
            local scaleSmall = CCScaleTo:create(0.5,0.4)
            local function clearIcon()
                icon:stopAllActions()
                icon:setVisible(false)
            end
            local clearFun = CCCallFuncN:create(clearIcon)
            local acArr = CCArray:create()
            acArr:addObject(scaleBig)
            acArr:addObject(scaleSmall)
            acArr:addObject(clearFun)
            local seq = CCSequence:create(acArr)
            icon:runAction(CCRepeatForever:create(seq))
            local thePos = table.remove(self.posClone, selectPos)
            self.lastSelectPos = thePos
            local rx = math.random(1,10)
            if rx > 5 then
                rx = rx - 10
            end
            local ry = math.random(1,10)
            if ry > 5 then
                ry = ry - 10
            end
            icon:setPosition(thePos.x+rx, self.radar:getContentSize().height - thePos.y +ry)
        end
    end
end

function acEquipSearchTab1ForKo:stopIconsActions()
    if self.showIconTable then
        for k,v in pairs(self.showIconTable) do
            if v then
                for k2,v2 in pairs(v) do
                    local icon = tolua.cast(v2,"CCSprite")
                    if icon then
                        icon:stopAllActions()
                        icon:setVisible(false)
                    end
                end
            end
        end
    end
end

function acEquipSearchTab1ForKo:clearIcons()
    if self.showIconTable then
        for k,v in pairs(self.showIconTable) do
            if v then
                for k2,v2 in pairs(v) do
                    local icon = tolua.cast(v,"CCSprite")
                    if icon then
                        icon:stopAllActions()
                        icon:removeFromParentAndCleanup(true)
                        icon = nil
                    end
                end
            end
        end
        self.showIconTable = {}
    end
end

function acEquipSearchTab1ForKo:setFadeAction(show,time)
    self.radarSearch:stopAllActions()
    if show then
        local fadeIn=CCFadeIn:create(0.5)
        local function doRotate()
            self.radarSearch:stopAllActions()
            local rotate = CCRotateBy:create(time,360)
            self.radarSearch:runAction(CCRepeatForever:create(rotate))
        end
        local doFun = CCCallFuncN:create(doRotate)
        local seq=CCSequence:createWithTwoActions(fadeIn,doFun)
        self.radarSearch:runAction(seq)
    else
        local fadeOut = CCFadeOut:create(0.5)
        self.radarSearch:runAction(fadeOut)
    end
end

function acEquipSearchTab1ForKo:initSearch()
    local cfg=acEquipSearchVoApi:getEquipSearchCfg()
    local oneCost=cfg.oneCost
    local tenCost=cfg.tenCost

    local capInSet = CCRect(20, 20, 10, 10)
    local function bgClick(hd,fn,idx)
    end

    local iconSize=30
    local costBgY = 27
    local costBgH = 180
    local centerY = costBgH/2 -- 中间坐标
    local space = 10

    local costBg2=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,bgClick)
    costBg2:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width - 40,costBgH))
    costBg2:setAnchorPoint(ccp(0,0))
    costBg2:setPosition(ccp(20,costBgY))
    self.bgLayer:addChild(costBg2,1)

    local searchLb2=GetTTFLabelWrap(getlocal("activity_equipSearch_search_times",{tenCost[1]}),25,CCSizeMake(costBg2:getContentSize().width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    searchLb2:setAnchorPoint(ccp(0,1))
    searchLb2:setPosition(ccp(10,centerY-space))
    costBg2:addChild(searchLb2)
    
    local hPos=10 + iconSize/2

    local needLb2=GetTTFLabel(getlocal("activity_equipSearch_need"),22)
    needLb2:setAnchorPoint(ccp(0,0.5))
    needLb2:setPosition(ccp(10,hPos))
    costBg2:addChild(needLb2)
    needLb2:setColor(G_ColorYellowPro)

    local gemIcon2X = 10 + needLb2:getContentSize().width + iconSize/2 + 5
    local gemIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    gemIcon2:setAnchorPoint(ccp(0.5,0.5))
    local scale=iconSize/gemIcon2:getContentSize().width
    gemIcon2:setScale(scale)
    gemIcon2:setPosition(ccp(gemIcon2X,hPos))
    costBg2:addChild(gemIcon2)

    local costLb2X = 10 + needLb2:getContentSize().width + iconSize + 10
    local costLb2=GetTTFLabel(tenCost[2][1],28)
    costLb2:setAnchorPoint(ccp(0,0.5))
    costLb2:setPosition(ccp(costLb2X,hPos))
    costBg2:addChild(costLb2,2)
    costLb2:setColor(G_ColorYellowPro)

    local costLb2x,costLb2y=costLb2:getPosition()
    local gemIcon3 = CCSprite:createWithSpriteFrameName("IconGold.png")
    gemIcon3:setAnchorPoint(ccp(0.5,0.5))
    local scale=iconSize/gemIcon2:getContentSize().width
    gemIcon3:setScale(scale)
    gemIcon3:setPosition(ccp(costLb2x+75+iconSize/2,hPos))
    costBg2:addChild(gemIcon3,2)

    local costLb3=GetTTFLabel(tenCost[2][2],22)
    costLb3:setAnchorPoint(ccp(0,0.5))
    costLb3:setPosition(ccp(costLb2x+75+iconSize,hPos))
    costBg2:addChild(costLb3,2)
    costLb3:setColor(G_ColorYellowPro)

    local line = CCSprite:createWithSpriteFrameName("redline.jpg")
    line:setScaleX((costLb2:getContentSize().width+iconSize+10)/line:getContentSize().width)
    line:setAnchorPoint(ccp(0,0.5))
    line:setPosition(ccp(costLb2x-iconSize,hPos))
    costBg2:addChild(line,5)

    local lineSp=CCSprite:createWithSpriteFrameName("battle_result_line.png")
    lineSp:setScale(costBg2:getContentSize().width/lineSp:getContentSize().width)
    lineSp:setPosition(ccp(costBg2:getContentSize().width/2,centerY))
    costBg2:addChild(lineSp)

    local searchLb1=GetTTFLabelWrap(getlocal("activity_equipSearch_search_times",{oneCost[1]}),25,CCSizeMake(costBg2:getContentSize().width-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    searchLb1:setAnchorPoint(ccp(0,1))
    searchLb1:setPosition(ccp(10,costBgH - space))
    costBg2:addChild(searchLb1,2)
    
    hPos = centerY + 10 + iconSize/2

    local needLb1=GetTTFLabel(getlocal("activity_equipSearch_need"),22)
    needLb1:setAnchorPoint(ccp(0,0.5))
    needLb1:setPosition(ccp(10,hPos))
    costBg2:addChild(needLb1,2)
    needLb1:setColor(G_ColorYellowPro)
    
    local gemIcon1X = 10 + needLb1:getContentSize().width + iconSize/2 + 5
    local gemIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    gemIcon1:setAnchorPoint(ccp(0.5,0.5))
    gemIcon1:setScale(scale)
    gemIcon1:setPosition(ccp(gemIcon1X,hPos))
    costBg2:addChild(gemIcon1,2)

    local costLb2X = 10 + needLb1:getContentSize().width + iconSize + 10
    local costLb1=GetTTFLabel(oneCost[2],22)
    costLb1:setAnchorPoint(ccp(0,0.5))
    costLb1:setPosition(ccp(costLb2X,hPos))
    costBg2:addChild(costLb1,2)
    costLb1:setColor(G_ColorYellowPro)

--[[
    local capInSet = CCRect(20, 20, 10, 10)
    local function bgClick(hd,fn,idx)
    end
    local costBg1=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,bgClick)
    costBg1:setContentSize(CCSizeMake(370,100))
    costBg1:setAnchorPoint(ccp(0,0.5))
    costBg1:setPosition(ccp(30,188))
    self.bgLayer:addChild(costBg1,1)

    local searchLb1
    -- if self.alignType==kCCTextAlignmentCenter then
        searchLb1=GetTTFLabelWrap(getlocal("activity_equipSearch_search_times",{oneCost[1]}),25,CCSizeMake(costBg1:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        searchLb1:setAnchorPoint(ccp(0.5,0.5))
        searchLb1:setPosition(ccp(costBg1:getContentSize().width*0.5,costBg1:getContentSize().height-30))
    -- else
        -- searchLb1,lbHeight=G_getRichTextLabel(self.searchLab1,nil,25,costBg1:getContentSize().width-100,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
        -- searchLb1:setAnchorPoint(ccp(0.5,1))
        -- searchLb1:setPosition(ccp(costBg1:getContentSize().width*0.5,costBg1:getContentSize().height-30+lbHeight*0.5))
    -- end
    costBg1:addChild(searchLb1,2)

    local scale=0.7
    local iconSize=30
    local gemIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    gemIcon1:setAnchorPoint(ccp(0.5,0.5))
    local scale=iconSize/gemIcon1:getContentSize().width
    local hPos=gemIcon1:getContentSize().height/2*scale+10
    gemIcon1:setScale(scale)
    gemIcon1:setPosition(ccp(costBg1:getContentSize().width/2,hPos))
    costBg1:addChild(gemIcon1,2)

    -- local needLb1=GetTTFLabelWrap(getlocal("activity_equipSearch_need"),22,CCSizeMake(costBg1:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local needLb1=GetTTFLabel(getlocal("activity_equipSearch_need"),22)
    needLb1:setAnchorPoint(ccp(1,0.5))
    needLb1:setPosition(ccp(costBg1:getContentSize().width/2-iconSize/2,hPos))
    costBg1:addChild(needLb1,2)
    needLb1:setColor(G_ColorYellowPro)

    local costLb1=GetTTFLabel(oneCost[2],22)
    costLb1:setAnchorPoint(ccp(0,0.5))
    costLb1:setPosition(ccp(costBg1:getContentSize().width/2+iconSize/2,hPos))
    costBg1:addChild(costLb1,2)
    costLb1:setColor(G_ColorYellowPro)

    local costBg2=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,bgClick)
    costBg2:setContentSize(CCSizeMake(370,100))
    costBg2:setAnchorPoint(ccp(0,0.5))
    costBg2:setPosition(ccp(30,82))
    self.bgLayer:addChild(costBg2,1)

    local searchLb2=GetTTFLabelWrap(getlocal("activity_equipSearch_search_times",{tenCost[1]}),25,CCSizeMake(costBg2:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    searchLb2:setAnchorPoint(ccp(0.5,0.5))
    searchLb2:setPosition(ccp(costBg2:getContentSize().width*0.5,costBg2:getContentSize().height-30))
    costBg2:addChild(searchLb2,2)

    local lSpace=45
    local gemIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    gemIcon2:setAnchorPoint(ccp(0.5,0.5))
    local scale=iconSize/gemIcon2:getContentSize().width
    gemIcon2:setScale(scale)
    gemIcon2:setPosition(ccp(costBg2:getContentSize().width/2-lSpace,hPos))
    costBg2:addChild(gemIcon2,2)

    -- local needLb2=GetTTFLabelWrap(getlocal("activity_equipSearch_need"),22,CCSizeMake(costBg2:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local needLb2=GetTTFLabel(getlocal("activity_equipSearch_need"),22)
    needLb2:setAnchorPoint(ccp(1,0.5))
    needLb2:setPosition(ccp(costBg2:getContentSize().width/2-iconSize/2-lSpace,hPos))
    costBg2:addChild(needLb2,2)
    needLb2:setColor(G_ColorYellowPro)

    local costLb2=GetTTFLabel(tenCost[2][1],22)
    costLb2:setAnchorPoint(ccp(0,0.5))
    costLb2:setPosition(ccp(costBg2:getContentSize().width/2+iconSize/2-lSpace,hPos))
    costBg2:addChild(costLb2,2)
    costLb2:setColor(G_ColorYellowPro)

    local costLb2x,costLb2y=costLb2:getPosition()
    local gemIcon3 = CCSprite:createWithSpriteFrameName("IconGold.png")
    gemIcon3:setAnchorPoint(ccp(0.5,0.5))
    local scale=iconSize/gemIcon2:getContentSize().width
    gemIcon3:setScale(scale)
    gemIcon3:setPosition(ccp(costLb2x+60+iconSize/2,hPos))
    costBg2:addChild(gemIcon3,2)

    local costLb3=GetTTFLabel(tenCost[2][2],22)
    costLb3:setAnchorPoint(ccp(0,0.5))
    costLb3:setPosition(ccp(costLb2x+60+iconSize,hPos))
    costBg2:addChild(costLb3,2)
    costLb3:setColor(G_ColorYellowPro)

    local line = CCSprite:createWithSpriteFrameName("redline.jpg")
    line:setScaleX((costLb2:getContentSize().width+iconSize+10)/line:getContentSize().width)
    line:setAnchorPoint(ccp(0,0.5))
    line:setPosition(ccp(costLb2x-iconSize,hPos))
    costBg2:addChild(line,5)
    --]]

    
    local function searchHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if acEquipSearchVoApi:checkCanSearch()==false then
            do return end
        end

        if self.actionForShowReward ~= nil then
            do return end
        end

        local cfg=acEquipSearchVoApi:getEquipSearchCfg()

        local oneCost=cfg.oneCost[2]
        local tenCost=cfg.tenCost[2][2]
        if tag==1 then
            local diffGems=oneCost-playerVoApi:getGems()
            if acEquipSearchVoApi:isSearchToday()==false then
                
            elseif diffGems>0 then
                GemsNotEnoughDialog(nil,nil,diffGems,self.layerNum+1,oneCost)
                do return end
            end
        else
            local diffGems2=tenCost-playerVoApi:getGems()
            if diffGems2>0 then
                GemsNotEnoughDialog(nil,nil,diffGems2,self.layerNum+1,tenCost)
                do return end
            end
        end

        local function searchCallback(fn,data)
            local isCost=acEquipSearchVoApi:isSearchToday()
            local ret,sData=base:checkServerData(data)
            if ret==true then
                local cfg=acEquipSearchVoApi:getEquipSearchCfg()
                local oneCost1=cfg.oneCost[2]
                local tenCost1=cfg.tenCost[2][2]
                if tag==1 then
                    if isCost==true then
                        playerVoApi:setValue("gems",playerVoApi:getGems()-oneCost1)
                    end
                else
                    playerVoApi:setValue("gems",playerVoApi:getGems()-tenCost1)
                end

                if sData.data.useractive and sData.data.useractive.equipSearch then
                    local equipSearch=sData.data.useractive.equipSearch
                    acEquipSearchVoApi:updateData(equipSearch)
                end

                if sData.data.equipSearch and sData.data.equipSearch.report and self and self.bgLayer then
                    local content={}
                    local report=sData.data.equipSearch.report or {}
                    local bottomStr=""
                    if base.harmonyversion==1 and sData.data.equipSearch and sData.data.equipSearch.hReward then
                        local rd=FormatItem(sData.data.equipSearch.hReward[1])[1]
                        G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                        bottomStr=getlocal("sh_activity_equipSearch_buy_award",{rd.name,rd.num})
                    end

                    for k,v in pairs(report) do
                        local awardTb=FormatItem(v[1]) or {}
                        for m,n in pairs(awardTb) do
                            local award=n or {}
                            local index=acEquipSearchVoApi:getIndexByNameAndNum(award.key,award.num)
                            table.insert(content,{award=award,point=v[2],index=index})
                            G_addPlayerAward(award.type,award.key,award.id,award.num,nil,true)
                        end
                    end
                    self.posClone = G_clone(self.posArr)--重新复制坐标集合，避免重复
                    
                    self.radar:stopAllActions()
                    self:stopIconsActions()
                    self.actionForShowReward = true

                    self.radarSearch:stopAllActions()

                    local rotate = CCRotateBy:create(0.5,360)
                    local function showRewardForTag1()
                       if tag==1 then
                            --有免费形式的显示，所以需要充值
                            tolua.cast(self.onceBtn:getChildByTag(21),"CCLabelTTF"):setString(self.btnLab1)
                            
                            --只有一个奖励的话不会走下面的confirmHandler返回awardIdx
                            local awardIdx=content[1].index
                            if awardIdx and awardIdx>0 then
                                local fadeOut = CCFadeOut:create(0.5)
                                self.radarSearch:runAction(fadeOut)
                                self:showGetReward(awardIdx) -- 显示奖励
                            end
                        end
                    end

                    local function showReward()
                        self.radarSearch:stopAllActions()
                        if content and SizeOfTable(content)>0 then
                            if tag ~= 1 then
                                local rotate = CCRotateBy:create(0.5,360)
                                self.radarSearch:runAction(CCRepeatForever:create(rotate))
                            end

                            local showNum = 1
                            local function confirmHandler(awardIdx)
                                if awardIdx and awardIdx>0 then
                                    self:showGetReward(awardIdx) -- 显示奖励
                                    if showNum < SizeOfTable(content) then
                                        showNum = showNum + 1
                                    else
                                        self:setFadeAction(false)
                                    end
                                else
                                    --点击确定按钮关闭面板
                                    self:startTotalActions()
                                end
                            end
                            local function endHandler()
                                self:setFadeAction(false)
                            end

                            smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),self.getRewardTitle,content,nil,true,self.layerNum+1,{confirmHandler,endHandler},true,true,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,bottomStr)
                        else
                            self:startTotalActions()
                        end
                    end
                    local showFunForTag1 = CCCallFuncN:create(showRewardForTag1)
                    local showFun = CCCallFuncN:create(showReward)
                    local acArr = CCArray:create()
                    acArr:addObject(rotate)
                    if tag == 1 then
                        acArr:addObject(showFunForTag1)
                        local delayTime = CCDelayTime:create(1)
                        acArr:addObject(delayTime)
                    end
                    acArr:addObject(showFun)
                    local seq = CCSequence:create(acArr)
                    self.radarSearch:runAction(seq)
                end

                if self.acEquipSearchDialog then
                    self.acEquipSearchDialog:refresh()
                end
            end
        end

        local once=cfg.oneCost[1]
        local ten=cfg.tenCost[1]
        if tag==1 then
            socketHelper:activeEquipsearch(1,searchCallback,once)
        elseif tag==2 then
            socketHelper:activeEquipsearch(1,searchCallback,ten)
        end
        
        
    end
    local textSize = 22
    if platCfg.platCfgBMImage[G_curPlatName()]~=nil  then
        textSize=20
    end
    
    self.onceBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",searchHandler,1,self.btnLab1,textSize,21)
    self.onceBtn:setAnchorPoint(ccp(0.5,0.5))
    local onceMune=CCMenu:createWithItem(self.onceBtn)
    onceMune:setAnchorPoint(ccp(0.5,0.5))
    onceMune:setPosition(ccp(costBg2:getContentSize().width-self.onceBtn:getContentSize().width/2-20,costBg2:getContentSize().height/4*3))
    onceMune:setTouchPriority(-(self.layerNum-1)*20-4)
    costBg2:addChild(onceMune,1)

    self.tenBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",searchHandler,2,self.btnLab2,textSize,22)
    self.tenBtn:setAnchorPoint(ccp(0.5,0.5))
    local tenMune=CCMenu:createWithItem(self.tenBtn)
    tenMune:setAnchorPoint(ccp(0.5,0.5))
    tenMune:setPosition(ccp(costBg2:getContentSize().width-self.tenBtn:getContentSize().width/2-20,costBg2:getContentSize().height/4))
    tenMune:setTouchPriority(-(self.layerNum-1)*20-4)
    costBg2:addChild(tenMune,1)
    


    if acEquipSearchVoApi:checkCanSearch()==false then
        self.onceBtn:setEnabled(false)
        self.tenBtn:setEnabled(false)
        self:setShenHeBtnEnabled(false)
    else
        self:setShenHeBtnEnabled(true)
        self.onceBtn:setEnabled(true)
        self.tenBtn:setEnabled(true)

        if acEquipSearchVoApi:isSearchToday()==false then
            self:updataShenHe(true)
            tolua.cast(self.onceBtn:getChildByTag(21),"CCLabelTTF"):setString(getlocal("activity_equipSearch_free_btn"))
        else
            self:updataShenHe(false)
            tolua.cast(self.onceBtn:getChildByTag(21),"CCLabelTTF"):setString(self.btnLab1)
        end
    end

    
   local function callBtn1()
        searchHandler(1)
    end

    local function callBtn2()
        searchHandler(2)
    end
    
    self.shBtn1=G_getShenHe_btn2(1,self.btnLab1,oneCost[2],callBtn1)
    self.shBtn1.btn:setAnchorPoint(ccp(0.5,0))
    self.menuDesc1=CCMenu:createWithItem(self.shBtn1.btn)
    self.menuDesc1:setTouchPriority(-(self.layerNum-1)*20-5)
    self.menuDesc1:setPosition(ccp(G_VisibleSizeWidth*0.25,40))
    self.bgLayer:addChild(self.menuDesc1,10)

    self.shBtn2=G_getShenHe_btn2(1,self.btnLab2,tenCost[2][2],callBtn2)
    self.shBtn2.btn:setAnchorPoint(ccp(0.5,0))
    self.menuDesc2=CCMenu:createWithItem(self.shBtn2.btn)
    self.menuDesc2:setTouchPriority(-(self.layerNum-1)*20-5)
    self.menuDesc2:setPosition(ccp(G_VisibleSizeWidth*0.75,40))
    self.bgLayer:addChild(self.menuDesc2,10)

    self.shenHedescLb=GetTTFLabel(self.shenheLb,25)
    self.shenHedescLb:setAnchorPoint(ccp(0.5,0))
    self.shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,160))
    self.shenHedescLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(self.shenHedescLb)

    -- costBg1:setVisible(self.isV)
    costBg2:setVisible(self.isV)
    self.onceBtn:setVisible(self.isV)
    self.tenBtn:setVisible(self.isV)

    self.menuDesc1:setVisible(not self.isV)
    self.menuDesc2:setVisible(not self.isV)
    self.shenHedescLb:setVisible(not self.isV)

end
--关闭全部的动画
function acEquipSearchTab1ForKo:stopTotalActions()
    self.radar:stopAllActions()
    self:stopIconsActions()
    self.radarSearch:stopAllActions()
    self.noAction = true
end

function acEquipSearchTab1ForKo:startTotalActions()
    self:stopIconsActions()
    self:createIconForAward()
    self:setFadeAction(true,4)--正常旋转雷达
    self.noAction = nil
    self.actionForShowReward = nil
end

function acEquipSearchTab1ForKo:refresh()
    if self and self.bgLayer then
        if acEquipSearchVoApi:checkCanSearch()==false then
            self.onceBtn:setEnabled(false)
            self.tenBtn:setEnabled(false)
            self:setShenHeBtnEnabled(false)
        else
            self:setShenHeBtnEnabled(true)
            self.onceBtn:setEnabled(true)
            self.tenBtn:setEnabled(true)

            if acEquipSearchVoApi:isSearchToday()==false then
                tolua.cast(self.onceBtn:getChildByTag(21),"CCLabelTTF"):setString(getlocal("activity_equipSearch_free_btn"))
                self:updataShenHe(true)

            else
                tolua.cast(self.onceBtn:getChildByTag(21),"CCLabelTTF"):setString(self.btnLab1)
                self:updataShenHe(false)
            end
        end

        if self.collectLb then
            local acVo = acEquipSearchVoApi:getAcVo()
            local tNum=acVo.point or 0
            self.collectLb:setString(getlocal("ac_collect_tab2_tips",{tNum}))
        end
        if self.descLb then
            if acEquipSearchVoApi:acIsStop()==true then
                self.descLb:setString(getlocal("activity_equipSearch_time_end"))
            else
                local timeStr=acEquipSearchVoApi:getTimeStr()
                self.descLb:setString(timeStr)
            end
        end

    end
    
end



function acEquipSearchTab1ForKo:initShenHe()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acEquipSearchVoApi.acNameStr)
        local reward = FormatItem(rewardData)[1]
        local reward2 = G_clone(reward)
        reward2.num = reward2.num*10

        self.isV=false

        self.btnLab1=getlocal("sh_activity_equipSearch_once_btn")
        self.btnLab2=getlocal("sh_activity_equipSearch_ten_btn")
        self.shenheLb=getlocal("sh_active_equipSearch_shenHeDesc",{reward.name})
        self.getRewardTitle=getlocal("sh_activity_equipSearch_total")
        self.logStr1=getlocal("sh_active_Tankjianianhua_btnLab",{1})
        self.logStr2=getlocal("sh_active_Tankjianianhua_btnLab",{10})

        self.infoTb={" ",getlocal("sh_activity_equipSearch_search_tip_7"),getlocal("sh_activity_equipSearch_search_tip_6",{reward.name}),getlocal("sh_activity_equipSearch_search_tip_5",{reward.name}),getlocal("sh_activity_equipSearch_search_tip_4",{reward.name}),getlocal("sh_activity_equipSearch_search_tip_3",{reward.name}),getlocal("sh_activity_equipSearch_search_tip_2",{reward.name}),getlocal("sh_activity_equipSearch_search_tip_1",{reward.name})," "}
    else

        self.isV=true

        local cfg=acEquipSearchVoApi:getEquipSearchCfg()
        self.btnLab1=getlocal("activity_equipSearch_once_btn")
        self.btnLab2=getlocal("activity_equipSearch_ten_btn")
        self.logStr1=getlocal("activity_equipSearch_once_btn")
        self.logStr2=getlocal("activity_equipSearch_ten_btn")
        self.shenheLb=""
        self.getRewardTitle=getlocal("activity_equipSearch_total")
        self.infoTb={" ",getlocal("activity_equipSearch_search_tip_6"),getlocal("activity_equipSearch_search_tip_5"),getlocal("activity_equipSearch_search_tip_4"),getlocal("activity_equipSearch_search_tip_3"),getlocal("activity_equipSearch_search_tip_2"),getlocal("activity_equipSearch_search_tip_1")," "}
    end

    -- local ssx=G_VisibleSizeWidth*0.5
    -- local ssy=100
    -- local lbTb={self.btnLab1,self.btnLab2}
    -- G_addHistoryBtn2(6,self.bgLayer,self.layerNum,ssx,ssy,lbTb)
end

function acEquipSearchTab1ForKo:updataShenHe(isFree)
    if base.harmonyversion==1 and self.shBtn1 and self.shBtn2 then
        self.shBtn1:updata(isFree)
        self.shBtn2:setEnabled(not isFree)
    end    
end

function acEquipSearchTab1ForKo:setShenHeBtnEnabled(isShow)
    if base.harmonyversion==1 and self.shBtn1 and self.shBtn2 then
        self.shBtn1:setEnabled(isShow)
        self.shBtn2:setEnabled(isShow)
    end    
end


function acEquipSearchTab1ForKo:dispose()
    self:clearIcons()
    self.showIconTable = nil
    if self.flicker then
        self.flicker:stopAllActions()
    end
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/mainUi/activity/equipsearchForKobg.jpg")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/mainUi/activity/equipsearchForKomove.png")
    self.flicker=nil
    self.layerNum=nil
    self.selectedTabIndex=nil
    self.acEquipSearchDialog=nil

    self.spTab=nil
    self.spSize=nil
    self.onceBtn=nil
    self.tenBtn=nil
    self.bgLayer=nil
    self.descLb=nil
    self.radar = nil
    self.radarSearch = nil
    self.posArr = nil
    self.posClone = nil
    self.noAction = nil
    self.actionForShowReward = nil 
    self.lastSelectPos = nil
    self=nil
end






