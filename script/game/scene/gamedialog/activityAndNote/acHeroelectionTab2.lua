acHeroelectionTab2=commonDialog:new()

function acHeroelectionTab2:new(key)
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.key=key
    self.acVoApi=nil
    if key=="heroelection" then
        self.acVoApi=acHeroelectionVoApi
    elseif key=="bzdh" then
        self.acVoApi=acBzdhVoApi
    elseif key=="epichero" then
        self.acVoApi=acEpicheroVoApi
    elseif key=="huoxianmingjiang" then
        self.acVoApi=acHuoxianmingjiangVoApi
    end
    return nc
end 

function acHeroelectionTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.allRewardTb={}
    self:initTableView()
    return self.bgLayer
end

function acHeroelectionTab2:init2(layerNum,parent)
    return self:init(layerNum,parent)
end

function acHeroelectionTab2:initTableView()
    self.posY=G_VisibleSizeHeight - 160
    self:initInfo()
    self:initHero()
    self:initBtn()
    self:updateUI()
end

function acHeroelectionTab2:initInfo()
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, self.posY))
    self.bgLayer:addChild(backSprie)
    self.posY=backSprie:getPositionY()-backSprie:getContentSize().height

    local desLabel = G_LabelTableView(CCSizeMake(titleW-80,130),getlocal("ac_heroelection_desc_tab2"),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        
        local tabStr={"",getlocal("ac_heroelection_tab2_info3"),"\n",getlocal("ac_heroelection_tab2_info2"),"\n",getlocal("ac_heroelection_tab2_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    menuItemDesc:setScale(1.2)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH*0.5))
    backSprie:addChild(menuDesc,1)
end

function acHeroelectionTab2:updateUI(heroId)
    self.heroId=heroId
    local vo=self.acVoApi:getAcVo()

    self.addSp:setVisible(true)
    self.oneCostNode:setVisible(false)
    if self.heroIcon then
        self.heroIcon:removeFromParentAndCleanup(true)
        self.heroIcon=nil
    end
    self.allRewardTb={}
    self.tipLb3:setVisible(true)

    if heroId then
        self.tipLb3:setVisible(false)
        self.allRewardTb=self:getAllReward()
        self.addSp:setVisible(false)
        self.oneCostNode:setVisible(true)
        local propInfo=FormatItem(vo.costItem)[1]
        local bagNum=bagVoApi:getItemNumId(propInfo.id)
        self.costSpLb:setString(bagNum.."/".."1")
        if bagNum>0 then
            self.costSpLb:setColor(G_ColorWhite)
        else
            self.costSpLb:setColor(G_ColorRed)
        end

        self.lineLb:setPosition(ccp(self.costSpLb:getPositionX()+self.costSpLb:getContentSize().width,0))
        self.gemSp:setPosition(ccp(self.lineLb:getPositionX()+self.lineLb:getContentSize().width,0))
        self.costLb:setString(vo.costGems)
        if playerVoApi:getGems()>vo.costGems then
            self.costLb:setColor(G_ColorWhite)
        else
            self.costLb:setColor(G_ColorRed)
        end
        self.costLb:setPosition(ccp(self.gemSp:getPositionX()+self.gemSp:getContentSize().width,0))
        self.oneCostNode:setPosition(ccp(0,self.oneTrainBtn:getContentSize().height))
        if bagNum>0 then
            self.costSp:setVisible(true)
            self.costSpLb:setVisible(true)
            self.lineLb:setVisible(true)
        else
            self.costSp:setVisible(false)
            self.costSpLb:setVisible(false)
            self.lineLb:setVisible(false)
            self.gemSp:setPosition(ccp(50,0))
            self.costLb:setPosition(ccp(self.gemSp:getPositionX()+self.gemSp:getContentSize().width,0))
            self.oneCostNode:setPosition(ccp(0,self.oneTrainBtn:getContentSize().height))
        end

        local heroIcon = CCSprite:createWithSpriteFrameName(heroListCfg[heroId].heroIcon)
        self.heroDesc:addChild(heroIcon)
        heroIcon:setScale(0.7)
        heroIcon:setPosition(ccp(0.5,0.5))
        heroIcon:setPosition(ccp(self.heroDesc:getContentSize().width*0.5,self.heroDesc:getContentSize().height-heroIcon:getContentSize().height*0.5+15))
        self.heroIcon=heroIcon
    end

    -- local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    -- self.tv:recoverToRecordPoint(recordPoint)
end

function acHeroelectionTab2:initHero()
    local heroSize=25
    if G_isLongLanguage()==true then 
        heroSize=18
    end
    
    local tipLb = GetTTFLabel(getlocal("ac_heroelection_tab2_tips2"),heroSize)
    tipLb:setAnchorPoint(ccp(0.5,1))
    tipLb:setPosition(ccp(G_VisibleSizeWidth*0.5, self.posY-5))
    self.bgLayer:addChild(tipLb)
    self.posY=self.posY-tipLb:getContentSize().height-5

    local function heroTouch(tag,object)
        local function callFun(isSelect,heroId)
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImageNoPressed.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImage.plist")

            if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/hero_icon_ar.plist")
            end
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons1.plist")--英雄头像
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons2.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroHonor.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroUpgradeImages.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")
            if isSelect==true then
                self:updateUI(heroId)
            else
                self:updateUI()
            end
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHeroelectionManager"
        local td=acHeroelectionManager:new(self.layerNum,callFun,self.acVoApi,self.key)
        local tbArr={}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("heroManage"),true,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local heroDesc=GetButtonItem("heroelection_heroBkg.png","heroelection_heroBkg.png","heroelection_heroBkg.png",heroTouch)
    heroDesc:setAnchorPoint(ccp(0.5,1))
    local heroItem=CCMenu:createWithItem(heroDesc)
    heroItem:setTouchPriority(-(self.layerNum-1)*20-5)
    heroItem:setPosition(ccp(G_VisibleSizeWidth*0.5,self.posY-10))
    self.bgLayer:addChild(heroItem)
    self.heroDesc=heroDesc

    local addSp=CCSprite:createWithSpriteFrameName("heroelection_plus.png")
    addSp:setAnchorPoint(ccp(0.5,0.5))
    addSp:setPosition(ccp(heroDesc:getContentSize().width*0.5,heroDesc:getContentSize().height*0.5))
    heroDesc:addChild(addSp)
    self.addSp=addSp
    self.posY=self.posY-heroDesc:getContentSize().height-5

    local tipLb2 = GetTTFLabel(getlocal("ac_heroelection_tab2_tips3"),heroSize)
    tipLb2:setAnchorPoint(ccp(0,1))
    tipLb2:setPosition(ccp(30, self.posY-25))
    self.bgLayer:addChild(tipLb2)
    self.posY=self.posY-tipLb2:getContentSize().height-5

    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, self.posY-200))
    backSprie:setPosition(ccp(30, self.posY-20))
    self.bgLayer:addChild(backSprie)

    local wenliSp=CCSprite:createWithSpriteFrameName("heroelection_tab2bkg.png")
    wenliSp:setAnchorPoint(ccp(0.5,0.5))
    wenliSp:setPosition(ccp(backSprie:getContentSize().width*0.5,backSprie:getContentSize().height*0.5))
    backSprie:addChild(wenliSp)

    local tipLb3 = GetTTFLabel(getlocal("ac_heroelection_tab2_tip10"),heroSize)
    tipLb3:setAnchorPoint(ccp(0.5,0.5))
    tipLb3:setPosition(ccp(backSprie:getContentSize().width*0.5,backSprie:getContentSize().height*0.5))
    backSprie:addChild(tipLb3)
    self.tipLb3=tipLb3

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-70,backSprie:getContentSize().height-10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(35,backSprie:getPositionY()-backSprie:getContentSize().height+5))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    local capInSet1 = CCRect(10, 10, 1, 1)
    local topSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",capInSet1,function()end);
    topSp:setAnchorPoint(ccp(0,0))
    topSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-backSprie:getPositionY()-200))
    self.bgLayer:addChild(topSp,1000)
    topSp:setPosition(ccp(0,backSprie:getPositionY()))
    topSp:setTouchPriority(-(self.layerNum-1)*20-4)
    topSp:setOpacity(0)

    local bottomSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",capInSet1,function()end);
    bottomSp:setAnchorPoint(ccp(0,0))
    bottomSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,self.tv:getPositionY()))
    self.bgLayer:addChild(bottomSp)
    bottomSp:setPosition(ccp(0,0))
    bottomSp:setTouchPriority(-(self.layerNum-1)*20-4)
    bottomSp:setOpacity(0)
end

function acHeroelectionTab2:eventHandler(handler,fn,idx,cel)
    local cellW=110
  local acVo=self.acVoApi:getAcVo()
  if fn=="numberOfCellsInTableView" then
    return math.ceil(SizeOfTable(self.allRewardTb)/5)
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth-70,cellW)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    for i=1,5 do
        if idx*5+i > SizeOfTable(self.allRewardTb) then
            return cell
        end
        local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10,10,1,1),function () end)
        backSprie:setContentSize(CCSizeMake(cellW-5,cellW-5))
        backSprie:setAnchorPoint(ccp(0,0))
        backSprie:setPosition((i-1)*cellW,0)
        cell:addChild(backSprie)

        local award=FormatItem(self.allRewardTb[idx*5+i])[1]
        local icon,iconScale
        local function checkTvScroll()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
        icon,iconScale=G_getItemIcon(award,cellW-20,true,self.layerNum,checkTvScroll)
        -- end
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(backSprie:getContentSize().width*0.5,backSprie:getContentSize().height*0.5)
        backSprie:addChild(icon)
        local numLb=GetTTFLabel("x"..FormatNumber(award.num),25/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)
    end
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acHeroelectionTab2:getAllReward()
    local tb={}
    local vo=self.acVoApi:getAcVo()
    if vo.e1 and vo.e1>0 then
        table.insert(tb,{f={e1=vo.e1}})
    end
    if vo.e2 and vo.e2>0 then
        table.insert(tb,{f={e2=vo.e2}})
    end
    if vo.e3 and vo.e3>0 then
        table.insert(tb,{f={e3=vo.e3}})
    end
    if vo.point1 and vo.point1>0 then
        table.insert(tb,{m={p=vo.point1}})
    end
    if vo.point2 and vo.point2>0 then
        table.insert(tb,{n={p=vo.point2}})
    end
    if vo.heroexp and vo.heroexp>0 then
        table.insert(tb,{h={e=vo.heroexp}})
    end
    if vo.props and SizeOfTable(vo.props)>0 then
        for k,v in pairs(vo.props) do
            table.insert(tb,v)
        end
    end

    return tb
end

function acHeroelectionTab2:initBtn()
    local heroSize=25
    if G_isLongLanguage()==true then 
        heroSize=20
    end
    local tipLb = GetTTFLabel(getlocal("ac_heroelection_tab2_tips4"),heroSize)
    tipLb:setAnchorPoint(ccp(0.5,0))
    tipLb:setColor(G_ColorYellowPro)
    tipLb:setPosition(ccp(G_VisibleSizeWidth*0.5, 30))
    self.bgLayer:addChild(tipLb)

    local vo=self.acVoApi:getAcVo()
    local function onceTrainHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data.equip and sData.data.equip.info and heroEquipVoApi then
                    heroEquipVoApi:formatInfoData(sData.data.equip.info)
                end
                if sData.data.heroelection then
                    self.acVoApi:updata(sData.data.heroelection)
                end

                if sData.data.bzdh then
                    self.acVoApi:updata(sData.data.bzdh)
                end
                
                local playerGem=playerVoApi:getGems()
                playerVoApi:setGems(playerGem-vo.costGems)

                if sData.data.preview then
                    self.acVoApi:updata(sData.data.preview)
                end
                self:updateUI()

                local awardTb={}
                local allAwardTb=self:getAllReward()
                for k,v in pairs(allAwardTb) do
                    local award=FormatItem(v)[1]
                    table.insert(awardTb, award)
                    G_addPlayerAward(award.type, award.key, award.id,tonumber(award.num),nil,true)
                end
                G_showRewardTip(awardTb,true)
            end
        end
        local propInfo=FormatItem(vo.costItem)[1]
        local bagNum=bagVoApi:getItemNumId(propInfo.id)
        local isUsePro=2
        if bagNum>0 then
            isUsePro=1
        end
        if self.key=="heroelection" then
            socketHelper:heroelection_rebirth(self.heroId,2,isUsePro,realSwitchSubTab)
        elseif(self.key=="bzdh")then
            socketHelper:bzdh_rebirth(self.heroId,2,isUsePro,realSwitchSubTab)
        else
            socketHelper:hero_rebirt(self.heroId,2,isUsePro,realSwitchSubTab,self.key)
        end
    end

    local function clkHandler()
        if self.heroId==nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_heroelection_tab2_tip10"),30)
            do return end
        end

        if vo.costGems>playerVoApi:getGems() then
            GemsNotEnoughDialog(nil,nil,vo.costGems-playerVoApi:getGems(),self.layerNum+1,vo.costGems,nil)
            return
        end

        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
        allianceSmallDialog:initOKDialog(onceTrainHandler,getlocal("ac_heroelection_tab2_sureLab"),self.layerNum+1)
    end
    local oneTrainBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",clkHandler,nil,getlocal("ac_heroelection_tab2_btn"),25,11)
    oneTrainBtn:setAnchorPoint(ccp(0.5,0))
    local oneTrainMenu=CCMenu:createWithItem(oneTrainBtn)
    oneTrainMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    oneTrainMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,65))
    self.bgLayer:addChild(oneTrainMenu)
    self.oneTrainBtn=oneTrainBtn

    self.oneCostNode=CCNode:create()
    self.oneCostNode:setAnchorPoint(ccp(0.5,0))
    oneTrainBtn:addChild(self.oneCostNode)

    local propInfo=FormatItem(vo.costItem)[1]
    self.costSp=CCSprite:createWithSpriteFrameName(propInfo.pic)
    self.costSp:setAnchorPoint(ccp(0,0))
    self.costSp:setScale(0.3)
    self.oneCostNode:addChild(self.costSp)

    self.costSpLb=GetTTFLabel(0,25)
    self.costSpLb:setPosition(ccp(self.costSp:getContentSize().width*0.3,0))
    self.costSpLb:setAnchorPoint(ccp(0,0))
    self.oneCostNode:addChild(self.costSpLb)

    self.lineLb=GetTTFLabel(" / ",30)
    self.lineLb:setAnchorPoint(ccp(0,0))
    self.oneCostNode:addChild(self.lineLb)

    self.gemSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    self.gemSp:setAnchorPoint(ccp(0,0))
    self.oneCostNode:addChild(self.gemSp)

    self.costLb=GetTTFLabel(vo.costGems,25)
    self.costLb:setAnchorPoint(ccp(0,0))
    self.oneCostNode:addChild(self.costLb)
end

function acHeroelectionTab2:dispose()
    self.allRewardTb={}
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
