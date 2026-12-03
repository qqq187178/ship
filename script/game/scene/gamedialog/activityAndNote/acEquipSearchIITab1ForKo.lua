acEquipSearchIITab1ForKo={}

function acEquipSearchIITab1ForKo:new()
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

    return nc
end

function acEquipSearchIITab1ForKo:init(layerNum,selectedTabIndex,acEquipSearchDialog)
    self.layerNum=layerNum
    self.selectedTabIndex=selectedTabIndex
    self.acEquipSearchDialog=acEquipSearchDialog
    self.bgLayer=CCLayer:create()
    self:initDesc()
    self:initRadar()
    self:initSearch()
    self.noAction = nil
    return self.bgLayer
end

function acEquipSearchIITab1ForKo:initDesc()
    local capInSet = CCRect(40, 40, 10, 10)
    local function bgClick(hd,fn,idx)
    end
    local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,bgClick)
    titleBg:setContentSize(CCSizeMake(G_VisibleSize.width-40,80))
    titleBg:setAnchorPoint(ccp(0,0))
    titleBg:setPosition(ccp(20,G_VisibleSize.height-85-80-80))
    self.bgLayer:addChild(titleBg,1)

    local descStr
    if acEquipSearchIIVoApi:acIsStop()==true then
        descStr=getlocal("activity_equipSearch_time_end")
    else
        descStr=acEquipSearchIIVoApi:getTimeStr()
        descStr2=acEquipSearchIIVoApi:getRewardTimeStr( )
    end
    if acEquipSearchIIVoApi:acIsStop()==true then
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
        local strTab={" ",getlocal("activity_equipSearch_search_tip_6"),"\n",getlocal("activity_equipSearch_search_tip_5"),"\n",getlocal("activity_equipSearch_search_tip_4"),"\n",getlocal("activity_equipSearch_search_tip_3"),"\n",getlocal("activity_equipSearch_search_tip_2"),"\n",getlocal("activity_equipSearch_search_tip_1")," "}
        local colorTab={nil,G_ColorYellow,G_ColorYellow,G_ColorWhite,G_ColorWhite,G_ColorYellow,G_ColorWhite,nil}
        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,strTab,25,colorTab)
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

end

function acEquipSearchIITab1ForKo:initRadar()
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

function acEquipSearchIITab1ForKo:createIconForAward()

    local cfg=acEquipSearchIIVoApi:getEquipSearchCfg()
    local awardPool=cfg.pool or {}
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
            local index = award.index
            local isHad = false
            if self.showIconTable and self.showIconTable[index] then
                for k,v in pairs(self.showIconTable[index]) do
                    local theIcon = tolua.cast(v,"CCSprite")
                    if theIcon and theIcon:isVisible()==false and theIcon.canUse and theIcon.canUse == true then
                        icon = theIcon
                        icon:setVisible(true)
                        isHad = true
                        icon["canUse"] = nil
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
                    local pic=accessoryCfg.propCfg[aid].icon
                    icon=LuaCCSprite:createWithSpriteFrameName(pic,nilFunc)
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
            -- acArr:addObject(delayT)
            acArr:addObject(createFun)
            local seq = CCSequence:create(acArr)
            icon:runAction(seq)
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


function acEquipSearchIITab1ForKo:showGetReward(awardIdx)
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
                    isHad = true
                    icon["canUse"] = nil
                    break
                end
            end                
        end

        if isHad == false then
            local cfg=acEquipSearchIIVoApi:getEquipSearchCfg()
            local awardPool=cfg.pool or {}
            local aid
            for k,v in pairs(awardPool) do
                if v and v.index == awardIdx then
                     aid = v.aid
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
                    local pic=accessoryCfg.propCfg[aid].icon
                    icon=LuaCCSprite:createWithSpriteFrameName(pic,nilFunc)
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

function acEquipSearchIITab1ForKo:stopIconsActions()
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

function acEquipSearchIITab1ForKo:clearIcons()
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

function acEquipSearchIITab1ForKo:setFadeAction(show,time)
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

function acEquipSearchIITab1ForKo:initSearch()
    local cfg=acEquipSearchIIVoApi:getEquipSearchCfg()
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

    local searchLb2=GetTTFLabelWrap(getlocal("activity_equipSearch_search_times",{tenCost[1]}),25,CCSizeMake(costBg2:getContentSize().width-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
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

    local searchLb1=GetTTFLabelWrap(getlocal("activity_equipSearch_search_times",{oneCost[1]}),25,CCSizeMake(costBg2:getContentSize().width-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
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
    

    
    local function searchHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if acEquipSearchIIVoApi:checkCanSearch()==false then
            do return end
        end

        if self.actionForShowReward ~= nil then
            do return end
        end

        local cfg=acEquipSearchIIVoApi:getEquipSearchCfg()

        local oneCost=cfg.oneCost[2]
        local tenCost=cfg.tenCost[2][2]
        if tag==1 then
            local diffGems=oneCost-playerVoApi:getGems()
            if acEquipSearchIIVoApi:isSearchToday()==false then
                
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
            local isCost=acEquipSearchIIVoApi:isSearchToday()
            local ret,sData=base:checkServerData(data)
            if ret==true then
                local cfg=acEquipSearchIIVoApi:getEquipSearchCfg()
                local oneCost1=cfg.oneCost[2]
                local tenCost1=cfg.tenCost[2][2]
                if tag==1 then
                    if isCost==true then
                        playerVoApi:setValue("gems",playerVoApi:getGems()-oneCost1)
                    end
                else
                    playerVoApi:setValue("gems",playerVoApi:getGems()-tenCost1)
                end

                if sData.data.useractive and sData.data.useractive.equipSearchII then
                    local equipSearchII=sData.data.useractive.equipSearchII
                    acEquipSearchIIVoApi:updateData(equipSearchII)
                end
                if sData.data.equipSearchII and sData.data.equipSearchII.report and self and self.bgLayer then
                    local content={}
                    local report=sData.data.equipSearchII.report or {}
                    for k,v in pairs(report) do
                        local awardTb=FormatItem(v[1]) or {}
                        for m,n in pairs(awardTb) do
                            local award=n or {}
                            local index=acEquipSearchIIVoApi:getIndexByNameAndNum(award.key,award.num)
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
                            tolua.cast(self.onceBtn:getChildByTag(21),"CCLabelTTF"):setString(getlocal("activity_equipSearch_once_btn"))
                            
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

                            smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_equipSearch_total"),content,nil,true,self.layerNum+1,{confirmHandler,endHandler},true,true)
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

                if self.acEquipSearchIIDialog then
                    self.acEquipSearchIIDialog:refresh()
                end
            end
        end

        local once=cfg.oneCost[1]
        local ten=cfg.tenCost[1]
        if tag==1 then
            socketHelper:activeEquipsearchII(1,searchCallback,once)
        elseif tag==2 then
            socketHelper:activeEquipsearchII(1,searchCallback,ten)
        end
        
        
    end
    local textSize = 25
    if platCfg.platCfgBMImage[G_curPlatName()]~=nil  then
        textSize=20
    end
    self.onceBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",searchHandler,1,getlocal("activity_equipSearch_once_btn"),textSize,21)
    self.onceBtn:setAnchorPoint(ccp(0.5,0.5))
    local onceMune=CCMenu:createWithItem(self.onceBtn)
    onceMune:setAnchorPoint(ccp(0.5,0.5))
    onceMune:setPosition(ccp(self.bgLayer:getContentSize().width-self.onceBtn:getContentSize().width/2-50,costBgY + costBgH * 0.75))
    onceMune:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(onceMune,1)

    self.tenBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",searchHandler,2,getlocal("activity_equipSearch_ten_btn"),textSize,22)
    self.tenBtn:setAnchorPoint(ccp(0.5,0.5))
    local tenMune=CCMenu:createWithItem(self.tenBtn)
    tenMune:setAnchorPoint(ccp(0.5,0.5))
    tenMune:setPosition(ccp(self.bgLayer:getContentSize().width-self.tenBtn:getContentSize().width/2-50,costBgY + costBgH * 0.25))
    tenMune:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(tenMune,1)

    if acEquipSearchIIVoApi:checkCanSearch()==false then
        self.onceBtn:setEnabled(false)
        self.tenBtn:setEnabled(false)
    else
        self.onceBtn:setEnabled(true)
        self.tenBtn:setEnabled(true)

        if acEquipSearchIIVoApi:isSearchToday()==false then
            tolua.cast(self.onceBtn:getChildByTag(21),"CCLabelTTF"):setString(getlocal("activity_equipSearch_free_btn"))
        else
            tolua.cast(self.onceBtn:getChildByTag(21),"CCLabelTTF"):setString(getlocal("activity_equipSearch_once_btn"))
        end
    end

end
--关闭全部的动画
function acEquipSearchIITab1ForKo:stopTotalActions()
    self.radar:stopAllActions()
    self:stopIconsActions()
    self.radarSearch:stopAllActions()
    self.noAction = true
end

function acEquipSearchIITab1ForKo:startTotalActions()
    self:stopIconsActions()
    self:createIconForAward()
    self:setFadeAction(true,4)--正常旋转雷达
    self.noAction = nil
    self.actionForShowReward = nil
end

function acEquipSearchIITab1ForKo:refresh()
    if self and self.bgLayer then
        if acEquipSearchIIVoApi:checkCanSearch()==false then
            self.onceBtn:setEnabled(false)
            self.tenBtn:setEnabled(false)
        else
            self.onceBtn:setEnabled(true)
            self.tenBtn:setEnabled(true)

            if acEquipSearchIIVoApi:isSearchToday()==false then
                tolua.cast(self.onceBtn:getChildByTag(21),"CCLabelTTF"):setString(getlocal("activity_equipSearch_free_btn"))
            else
                tolua.cast(self.onceBtn:getChildByTag(21),"CCLabelTTF"):setString(getlocal("activity_equipSearch_once_btn"))
            end
        end

        if self.descLb then
            if acEquipSearchIIVoApi:acIsStop()==true then
                self.descLb:setString(getlocal("activity_equipSearch_time_end"))
            else
                local timeStr=acEquipSearchIIVoApi:getTimeStr()
                self.descLb:setString(timeStr)
            end
        end

    end
    
end

function acEquipSearchIITab1ForKo:dispose()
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






