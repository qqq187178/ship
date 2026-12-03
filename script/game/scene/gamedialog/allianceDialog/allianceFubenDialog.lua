allianceFubenDialog=commonDialog:new()

function allianceFubenDialog:new(fid,isBoss)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.fid=fid
    self.challengeBtn=nil

    self.useBtnTab={}
    self.cancelBtnTab={}
    self.usePropTab={}
    self.isBossFu=false
    if isBoss then
        self.isBossFu=isBoss
    end
    self.cellHeightTb={}
    self.allianceBossSp=nil
    self.allianceBossHp=0
    self.damageChangedListener=nil
    self.bossHpProcessSp=nil
    self.bossHpLb=nil
    self.timeLb=nil
    self.degreeLb=nil

    if self.isBossFu==true then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acOpenYear.plist")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    end

    return nc
end

--[[
--设置或修改每个Tab页签
function allianceFubenDialog:resetTab()

    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(self.bgSize.width/2-tabBtnItem:getContentSize().width/2,self.bgSize.height-tabBtnItem:getContentSize().height/2)
         elseif index==1 then
         tabBtnItem:setPosition(self.bgSize.width/2+tabBtnItem:getContentSize().width/2,self.bgSize.height-tabBtnItem:getContentSize().height/2)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
end
]]

--设置对话框里的tableView
function allianceFubenDialog:initTableView()
    local function damageChanged(event,data)
        if self then
            if data==nil or (data and data.changeType==1)then
                -- self:showBossDamageChangeLabel()
            end
            self:refreshBossDamage()
            self.allianceBossHp=allianceFubenVoApi:getAllianceBossHp()
            if self.challengeBtn then
                local attackMaxNum=allianceFubenVoApi:getDailyAttackNum()
                local fubenVo=allianceFubenVoApi:getFuben()

                if self.isBossFu==true and tonumber(self.allianceBossHp)<=0 or (fubenVo.attackCount>=attackMaxNum) then
                    self.challengeBtn:setEnabled(false)
                else
                    self.challengeBtn:setEnabled(true)
                end
            end
        end
    end
    self.damageChangedListener=damageChanged
    eventDispatcher:addEventListener("allianceBossFuben.damageChanged",damageChanged)

    self.allianceBossHp=allianceFubenVoApi:getAllianceBossHp()
    if self.isBossFu==true then
        self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-28,G_VisibleSizeHeight-250))
        self.panelLineBg:setAnchorPoint(ccp(0.5,1))
        self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-86)) 
    else
        self.panelLineBg:setContentSize(CCSizeMake(620,G_VisibleSize.height-180))
        self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2)) 
    end

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    if self.isBossFu==true then 
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-30,G_VisibleSizeHeight-253),nil)
    else
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-30,self.bgLayer:getContentSize().height-190),nil)
    end
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    if self.isBossFu==true then
        self.tv:setPosition(ccp(15,165))
        self.tv:setMaxDisToBottomOrTop(0)
    else
        self.tv:setPosition(ccp(15,95))
        self.tv:setMaxDisToBottomOrTop(120)
    end
    self.bgLayer:addChild(self.tv,1)
    

    self:doUserHandler()

    G_AllianceDialogTb["allianceFubenDialog"]=self
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function allianceFubenDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.isBossFu==true then
            return 1
        end
        return 3
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        if self.cellHeightTb[idx+1]==nil then
            local height=50
            if idx==0 then
                if self.isBossFu==true then
                    height=G_VisibleSizeHeight-253
                else
                    height=450
                end
            elseif idx==1 then
                height=200
            elseif idx==2 then
                height=760
            end
            self.cellHeightTb[idx+1]=height
        end
        tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-30,self.cellHeightTb[idx+1])
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellHeight=self.cellHeightTb[idx+1]
        local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(20, 20, 10, 10);
        local function cellClick(hd,fn,idx)
        return self:cellClick(idx)
        end
        local headSprie=LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",CCRect(20, 20, 10, 10),cellClick)
        headSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30, 50))
        headSprie:ignoreAnchorPointForPosition(false)
        headSprie:setAnchorPoint(ccp(0.5,0))
        headSprie:setIsSallow(false)
        headSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(headSprie)
        headSprie:setPosition(ccp(headSprie:getContentSize().width/2,cellHeight-headSprie:getContentSize().height))

        local headLabel
        if self.isBossFu==true then
            headSprie:setVisible(false)
            self:initBossContent(cell)
        else
            local sectionCfg=allianceFubenVoApi:getSectionCfg()[self.fid]
            local fubenVo=allianceFubenVoApi:getFuben()
            local tankNumTab=fubenVo.tank[self.fid] or {}
            if idx==0 then
                headLabel=GetTTFLabel(getlocal("alliance_challenge_use_prop_title"),G_t4)

                for i=1,2 do
                    local pid
                    if i==1 then
                        pid=17
                    elseif i==2 then
                        pid=18
                    end
                    local item=shopVoApi:getShopItemBySid(pid)
                    local itemNum=bagVoApi:getItemNumId(pid)
                    local hSpace=10

                    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
                    backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40, (cellHeight-headSprie:getContentSize().height)/2-4))
                    backSprie:ignoreAnchorPointForPosition(false)
                    backSprie:setAnchorPoint(ccp(0,0))
                    backSprie:setIsSallow(false)
                    backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
                    cell:addChild(backSprie)
                    backSprie:setPosition(ccp(5,(cellHeight-headSprie:getContentSize().height)/2*(i-1)+2))

                    local lbName=GetTTFLabel(getlocal(item.name),G_t4)
                    -- lbName:setColor(G_ColorGreen)
                    lbName:setPosition(150,140+hSpace)
                    lbName:setAnchorPoint(ccp(0,0.5));
                    backSprie:addChild(lbName,2)

                    local lbNum=GetTTFLabel(getlocal("propOwned")..itemNum,G_t11)
                    lbNum:setPosition(70,23+hSpace)
                    lbNum:setAnchorPoint(ccp(0.5,0.5));
                    backSprie:addChild(lbNum,2)

                    local sprite = CCSprite:createWithSpriteFrameName(item.icon);
                    sprite:setAnchorPoint(ccp(0,0.5));
                    sprite:setPosition(20,100+hSpace)
                    backSprie:addChild(sprite,2)

                    local labelSize = CCSize(270, 0);
                    local lbDescription=GetTTFLabelWrap(getlocal(item.description),G_t6,labelSize,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    lbDescription:setPosition(150,60+hSpace)
                    lbDescription:setAnchorPoint(ccp(0,0.5));
                    backSprie:addChild(lbDescription,2)

                    --[[
                    local gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png");
                    gemIcon:setPosition(ccp(480,100+hSpace));
                    backSprie:addChild(gemIcon,2)

                    local lbPrice=GetTTFLabel(item.gemCost,24)
                    lbPrice:setPosition(ccp(560,100+hSpace))
                    lbPrice:setAnchorPoint(ccp(1,0.5));
                    backSprie:addChild(lbPrice,2)
                    ]]  

                    local function usePropHandler(tag,object)
                        if self.tv:getIsScrolled()==true then
                            do return end
                        end
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end         
                        PlayEffect(audioCfg.mouseClick)

                        if itemNum<=0 then

                            local function touchBuy()
                                local function callbackBuyprop(fn,data)
                                    --local retTb=OBJDEF:decode(data)
                                    if base:checkServerData(data)==true then
                                        --统计购买物品
                                        statisticsHelper:buyItem("p"..item.sid,item.gemCost,1,item.gemCost)
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("buyPropPrompt",{getlocal(item.name)}),28)
                                        self.usePropTab["p"..tag]=1
                                        self.tv:reloadData()
                                    end
                                end
                                socketHelper:buyProc(tag,callbackBuyprop)
                            end
                            if playerVoApi:getGems()<tonumber(item.gemCost) then
                                local num=tonumber(item.gemCost)-playerVoApi:getGems()
                                GemsNotEnoughDialog(nil,nil,num,self.layerNum+1,tonumber(item.gemCost))
                            else
                                local smallD=smallDialog:new()
                                smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("prop_buy_tip",{item.gemCost,getlocal(item.name)}),nil,self.layerNum+1)
                            end

                            do return end
                        end

                        --tag:pid 17,18
                        -- if self.usePropTab["p"..tag]==1 then
                        --     self.usePropTab["p"..tag]=nil
                        --     tolua.cast(self.useBtnTab[i]:getChildByTag(100+i),"CCLabelTTF"):setString(getlocal("use"))
                        -- else
                        --     self.usePropTab["p"..tag]=1
                        --     tolua.cast(self.useBtnTab[i]:getChildByTag(100+i),"CCLabelTTF"):setString(getlocal("cancel"))
                        -- end

                        self.usePropTab["p"..tag]=1
                        self.useBtnTab[i]:setVisible(false)
                        self.useBtnTab[i]:setEnabled(false)
                        self.cancelBtnTab[i]:setVisible(true)
                        self.cancelBtnTab[i]:setEnabled(true)

                        -- local isUse=false
                        -- for k,v in pairs(self.usePropTab) do
                        --     if v==tag then
                        --         isUse=true
                        --         table.remove(self.usePropTab,k)
                        --         tolua.cast(self.useBtnTab[i]:getChildByTag(100+i),"CCLabelTTF"):setString(getlocal("use"))
                        --     end
                        -- end
                        -- if isUse==false then
                        --     table.insert(self.usePropTab,tag)
                        --     tolua.cast(self.useBtnTab[i]:getChildByTag(100+i),"CCLabelTTF"):setString(getlocal("cancel"))
                        -- end
                    end
                    local fSize=25
                    if G_getCurChoseLanguage()=="ru" then
                        fSize=20
                    end
                    local menuItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",usePropHandler,pid,getlocal("use"),fSize,100+i)
                    local scale=0.9
                    menuItem:setScale(scale)
                    local menu=CCMenu:createWithItem(menuItem)
                    menu:setPosition(ccp(self.bgLayer:getContentSize().width-menuItem:getContentSize().width/2*scale-50,menuItem:getContentSize().height/2*scale+hSpace))
                    menu:setTouchPriority(-(self.layerNum-1)*20-2)
                    backSprie:addChild(menu,6)
                    table.insert(self.useBtnTab,i,menuItem)

                    local function cancelPropHandler(tag,object)
                        if self.tv:getIsScrolled()==true then
                            do return end
                        end
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end         
                        PlayEffect(audioCfg.mouseClick)

                        --tag:pid 17,18
                        -- if self.usePropTab["p"..tag]==1 then
                        --     self.usePropTab["p"..tag]=nil
                        --     tolua.cast(self.useBtnTab[i]:getChildByTag(100+i),"CCLabelTTF"):setString(getlocal("use"))
                        -- else
                        --     self.usePropTab["p"..tag]=1
                        --     tolua.cast(self.useBtnTab[i]:getChildByTag(100+i),"CCLabelTTF"):setString(getlocal("cancel"))
                        -- end
                        self.usePropTab["p"..tag]=nil
                        self.useBtnTab[i]:setVisible(true)
                        self.useBtnTab[i]:setEnabled(true)
                        self.cancelBtnTab[i]:setVisible(false)
                        self.cancelBtnTab[i]:setEnabled(false)
                    end
                    local menuItem1=GetButtonItem("BtnGraySmall.png","BtnGraySmall_Down.png","BtnGraySmall_Down.png",cancelPropHandler,pid,getlocal("cancel"),25,100+i)
                    local scale=0.9
                    menuItem1:setScale(scale)
                    local menu1=CCMenu:createWithItem(menuItem1)
                    menu1:setPosition(ccp(self.bgLayer:getContentSize().width-menuItem1:getContentSize().width/2*scale-50,menuItem1:getContentSize().height/2*scale+hSpace))
                    menu1:setTouchPriority(-(self.layerNum-1)*20-2)
                    backSprie:addChild(menu1,6)
                    table.insert(self.cancelBtnTab,i,menuItem1)
                    menuItem1:setEnabled(false)
                    menuItem1:setVisible(false)

                    if self.usePropTab then
                        for k,v in pairs(self.usePropTab) do
                            if ("p"..pid)==k then
                                if v and tonumber(v) and tonumber(v)>0 then
                                    menuItem:setEnabled(false)
                                    menuItem:setVisible(false)
                                    menuItem1:setEnabled(true)
                                    menuItem1:setVisible(true)
                                end
                            end
                        end

                    end
                end
            elseif idx==1 then
                headLabel=GetTTFLabel(getlocal("alliance_challenge_award_title"),G_t4)


                local lbExp=GetTTFLabel(getlocal("alliance_challenge_exp",{sectionCfg.AllianceExp}),G_t6)
                lbExp:setAnchorPoint(ccp(0,0))
                lbExp:setPosition(20,90)
                cell:addChild(lbExp,2)

                local lbBox=GetTTFLabel(getlocal("alliance_challenge_box",{sectionCfg.boxstar}),G_t6)
                lbBox:setAnchorPoint(ccp(0,0))
                lbBox:setPosition(20,40)
                cell:addChild(lbBox,2)
            elseif idx==2 then
                headLabel=GetTTFLabel(getlocal("alliance_challenge_enemy_info"),G_t4)
                
                local tankTab=FormatItem(sectionCfg.tank,nil,true)

                local sizeLb=190*2+130
                for k=1,6 do
                    local width = self.bgLayer:getContentSize().width-(math.ceil(k/3))*300-30
                    local height = sizeLb-((k-1)%3)*190


                    local capInSet = CCRect(20, 20, 10, 10) 
                    local function touch()
                    end
                    local tankBg =LuaCCScale9Sprite:createWithSpriteFrameName("NoticeLine.png",capInSet,touch)
                    tankBg:setContentSize(CCSizeMake((self.bgLayer:getContentSize().width-60)/2,180))
                    tankBg:ignoreAnchorPointForPosition(false)
                    tankBg:setAnchorPoint(ccp(0,0))
                    tankBg:setPosition(ccp(width,height))
                    tankBg:setIsSallow(false)
                    tankBg:setTouchPriority(-(self.layerNum-1)*20-2)
                    cell:addChild(tankBg)


                    local rect = CCRect(0, 0, 50, 50)
                    local capInSet = CCRect(60, 20, 1, 1)
                    local function touch(hd,fn,idx)

                    end
                    local nameSp =LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",capInSet,touch)
                    nameSp:setContentSize(CCSizeMake(tankBg:getContentSize().width, 40))
                    nameSp:ignoreAnchorPointForPosition(false)
                    nameSp:setAnchorPoint(ccp(0.5,1))
                    nameSp:setIsSallow(false)
                    nameSp:setTouchPriority(-(self.layerNum-1)*20-2)
                    nameSp:setPosition(ccp(tankBg:getContentSize().width/2,tankBg:getContentSize().height-3))
                    tankBg:addChild(nameSp)

                    local bgScale=120/150
                    local function touchClick(hd,fn,idx)
                    end
                    local bgSp =LuaCCScale9Sprite:createWithSpriteFrameName("BgEmptyTank.png",CCRect(10, 10, 20, 20),touchClick)
                    bgSp:setContentSize(CCSizeMake(150,150))
                    bgSp:ignoreAnchorPointForPosition(false)
                    bgSp:setAnchorPoint(ccp(0.5,0.5))
                    bgSp:setIsSallow(false)
                    bgSp:setTouchPriority(-(self.layerNum-1)*20-2)
                    bgSp:setPosition(ccp(10+bgSp:getContentSize().width/2*bgScale,10+bgSp:getContentSize().height/2*bgScale))
                    tankBg:addChild(bgSp,1)
                    bgSp:setScale(bgScale)

                    
                    local tankNum=0
                    if tankNumTab[k] and tankNumTab[k][2] then
                        tankNum=tonumber(tankNumTab[k][2])
                    end
                    local tank=tankTab[k]
                    local txtSize=22
                    if tank and tank.name and tank.pic and tank.num then
                        local nameLable = GetTTFLabelWrap(tank.name,G_t11,CCSizeMake((self.bgLayer:getContentSize().width-60)/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                        nameLable:setAnchorPoint(ccp(0,0.5))
                        nameLable:setPosition(ccp(20,nameSp:getContentSize().height/2))
                        nameSp:addChild(nameLable,1)
                        -- nameLable:setColor(G_ColorGreen)
                
                        local icon = CCSprite:createWithSpriteFrameName(tank.pic)
                        icon:setPosition(getCenterPoint(bgSp))
                        bgSp:addChild(icon,2)
                        
                        local numLable = GetTTFLabel("("..tankNum.."/"..tank.num..")",G_t6)
                        numLable:setAnchorPoint(ccp(0.5,0))
                        numLable:setPosition(ccp(icon:getContentSize().width/2,10))
                        icon:addChild(numLable,2)

                        if tank.id and tankCfg[tank.id] then
                            tankTotalCfg=tankCfg[tank.id]
                            local spSize=50
                            local attackSp = CCSprite:createWithSpriteFrameName("pro_ship_attack.png")
                            local iconScale= spSize/attackSp:getContentSize().width
                            local propWidth=icon:getContentSize().width*bgScale+20+spSize/2
                            attackSp:setAnchorPoint(ccp(0.5,0.5))
                            attackSp:setPosition(propWidth,100)
                            tankBg:addChild(attackSp,2)
                            attackSp:setScale(iconScale)

                            local attLb=GetTTFLabel(math.ceil(tankTotalCfg.attack*sectionCfg.attributeUp.attack),G_t11)
                            attLb:setAnchorPoint(ccp(0,0.5))
                            attLb:setPosition(ccp(propWidth+spSize/2+10,100))
                            tankBg:addChild(attLb)


                            local lifeSp = CCSprite:createWithSpriteFrameName("pro_ship_life.png")
                            lifeSp:setAnchorPoint(ccp(0.5,0.5))
                            lifeSp:setPosition(propWidth,42)
                            tankBg:addChild(lifeSp,2)
                            lifeSp:setScale(iconScale)
                            
                            local lifeLb=GetTTFLabel(math.ceil(tankTotalCfg.life*sectionCfg.attributeUp.life),G_t11)
                            lifeLb:setAnchorPoint(ccp(0,0.5))
                            lifeLb:setPosition(ccp(propWidth+spSize/2+10,40))
                            tankBg:addChild(lifeLb)
                        end
                    end
                end
            end
        end
        if headLabel then
            headLabel:setPosition(getCenterPoint(headSprie))
            headSprie:addChild(headLabel,1)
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

function allianceFubenDialog:initBossContent(cell)

    local contentWidth = G_VisibleSizeWidth-30
    local contentHeight = G_VisibleSizeHeight-253
    local contentBg =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20,20,10,10),function()end)
    contentBg:setContentSize(CCSizeMake(contentWidth,contentHeight))
    contentBg:ignoreAnchorPointForPosition(false)
    contentBg:setAnchorPoint(ccp(0.5,0.5))
    contentBg:setPosition(ccp(contentWidth/2,contentHeight/2))
    contentBg:setIsSallow(false)
    contentBg:setTouchPriority(-(self.layerNum-1)*20-2)
    contentBg:setOpacity(0)
    cell:addChild(contentBg)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bossBg = CCSprite:create("ship/bossUiIcon.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bossBg:setAnchorPoint(ccp(0.5,0))
    bossBg:setPosition(ccp(contentBg:getContentSize().width/2,0))
    bossBg:setScaleX(contentWidth/bossBg:getContentSize().width)
    bossBg:setScaleY((contentHeight-50)/bossBg:getContentSize().height)
    contentBg:addChild(bossBg)

    local headSp = CCSprite:createWithSpriteFrameName("openYear_title_bkg.png")
    headSp:setPosition(ccp(contentWidth/2,contentHeight-headSp:getContentSize().height/2))
    cell:addChild(headSp)

    local fontSize = 25
    local headLabel=GetTTFLabel(getlocal("alliance_challenge_enemy_info"),fontSize+5)
    headLabel:setPosition(getCenterPoint(headSp))
    headSp:addChild(headLabel)

    local barHeight=40
    local hpSprite=AddProgramTimer(cell,ccp(contentWidth/2,contentHeight-headSp:getContentSize().height-5-barHeight/2),110,nil,nil,"alliance_boss_bar_bg.png","alliance_boss_bar.png",824,nil,nil,nil,nil,nil,true)
    hpSprite:setScaleX(2)
    hpSprite:setScaleY(2)
    hpSprite:setPosition(ccp(hpSprite:getPositionX(),hpSprite:getPositionY()+2))

    local curHp=allianceFubenVoApi:getAllianceBossHp()
    local maxHp=allianceFubenVoApi:getBossMaxHp()
    local percent=0
    if maxHp>0 then
        percent=(curHp/maxHp)*100
        percent=string.format("%4.2f",percent)
    end
    hpSprite:setPercentage(percent)
    local hpLb = GetTTFLabel(percent.."%",fontSize)
    hpLb:setScaleX(1/2)
    hpLb:setScaleY(1/2)
    hpLb:setPosition(getCenterPoint(hpSprite))
    hpSprite:addChild(hpLb)
    self.bossHpProcessSp=hpSprite
    self.bossHpLb=hpLb

    local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("openYear_top_bkg.png",CCRect(20, 20, 10, 10),function()end)
    rewardBg:setContentSize(CCSizeMake(headSp:getContentSize().width+30,180))
    rewardBg:setPosition(ccp(contentBg:getContentSize().width/2,contentBg:getContentSize().height/4-25))
    contentBg:addChild(rewardBg)
    local headSp2 = CCSprite:createWithSpriteFrameName("openYear_title_bkg.png")
    headSp2:setPosition(ccp(rewardBg:getContentSize().width/2,rewardBg:getContentSize().height-headSp:getContentSize().height/2))
    rewardBg:addChild(headSp2)
    local rewardLb = GetTTFLabel(getlocal("alliance_challenge_award_title"),30)
    rewardLb:setPosition(getCenterPoint(headSp2))
    headSp2:addChild(rewardLb)

    local rewards,addexp=allianceFubenVoApi:getBossFubenRewards()
    local lbExp=G_getRichTextLabel(getlocal("alliance_boss_reward_exp",{addexp}),nil,fontSize,(rewardBg:getContentSize().width-30),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)
    lbExp:setAnchorPoint(ccp(0,1))
    lbExp:setPosition(20,rewardBg:getContentSize().height-headSp2:getContentSize().height-20)
    rewardBg:addChild(lbExp)

    rewards=FormatItem(rewards)
    local rewardsStr=G_showRewardTip(rewards,false,true)
    local rewardsContentLb= G_getRichTextLabel(getlocal("alliance_boss_reward_members",{rewardsStr}),nil,fontSize,(rewardBg:getContentSize().width-30),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter,0,true)
    rewardsContentLb:setAnchorPoint(ccp(0,0.5))
    rewardsContentLb:setPosition(ccp(20,5+rewardsContentLb:getContentSize().height/2))
    rewardBg:addChild(rewardsContentLb)

    local bossTankIcon=CCSprite:createWithSpriteFrameName("t99999_1.png")
    if bossTankIcon==nil then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ship/t99999Image.plist")
        bossTankIcon=CCSprite:createWithSpriteFrameName("t99999_1.png")
    end
    bossTankIcon:setScale(0.9)
    bossTankIcon:setAnchorPoint(ccp(0.5,0.5))
    bossTankIcon:setPosition(contentBg:getContentSize().width/2,contentBg:getContentSize().height/2+230)
    bossTankIcon:setFlipY(true)
    bossTankIcon:setOpacity(0)
    contentBg:addChild(bossTankIcon)
    self.allianceBossSp=bossTankIcon 

    local nameLable = GetTTFLabelWrap(getlocal("alliance_boss_name"),35,CCSizeMake(contentBg:getContentSize().width/3,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    nameLable:setAnchorPoint(ccp(0,0.5))
    nameLable:setPosition(ccp(20,contentBg:getContentSize().height-headSp:getContentSize().height-barHeight-15-nameLable:getContentSize().height/2))
    -- nameLable:setColor(G_ColorYellowPro)
    contentBg:addChild(nameLable,1)
    local lv=allianceFubenVoApi:getAllianceBossKillCount()
    local degreeLb = GetTTFLabelWrap(getlocal("alliance_boss_degree",{getlocal("alliance_boss_checkpoint",{lv+1})}),fontSize,CCSizeMake(contentBg:getContentSize().width/3,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    degreeLb:setAnchorPoint(ccp(0,0.5))
    degreeLb:setPosition(ccp(20,nameLable:getPositionY()-nameLable:getContentSize().height/2-10-degreeLb:getContentSize().height/2))
    contentBg:addChild(degreeLb,1)
    self.degreeLb=degreeLb

    local state,lefttime=allianceFubenVoApi:getFubenBossState()
    local timeLb=GetTTFLabelWrap(getlocal("alliance_boss_back",{lefttime.."s"}),fontSize,CCSizeMake(contentBg:getContentSize().width/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    timeLb:setAnchorPoint(ccp(0,0.5))
    timeLb:setPosition(ccp(20,degreeLb:getPositionY()-degreeLb:getContentSize().height/2-10-timeLb:getContentSize().height/2))
    contentBg:addChild(timeLb,1)
    -- timeLb:setColor(G_ColorYellowPro)
    timeLb:setVisible(false)
    self.timeLb=timeLb
    if state==2 and tonumber(lefttime)>0 then
        timeLb:setVisible(true)
    end         
end

--点击tab页签 idx:索引
function allianceFubenDialog:tabClick(idx)
    -- for k,v in pairs(self.allTabs) do
    --     if v:getTag()==idx then
    --         v:setEnabled(false)
    --         self.selectedTabIndex=idx
    --         self.tv:reloadData()
    --         self:doUserHandler()
    --     else
    --         v:setEnabled(true)
    --     end
    -- end
end

--用户处理特殊需求,没有可以不写此方法
function allianceFubenDialog:doUserHandler()
    local function challengeHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/warDialog/tankStoryDialog"
        local td
        if self.isBossFu==true then
            td=tankStoryDialog:new(nil,0,nil,nil,nil,nil,true) --攻打副本boss不使用道具
        else
            td=tankStoryDialog:new(nil,self.fid,self.usePropTab)
        end
        if td then
            local tbArr={getlocal("fleetCard"),getlocal("dispatchCard"),getlocal("repair")}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("goFighting"),true,7)
            sceneGame:addChild(dialog,7)
        end
        self:close()   
    end

    local attackMaxNum=allianceFubenVoApi:getDailyAttackNum()
    local fubenVo=allianceFubenVoApi:getFuben()

    if self.challengeBtn==nil then
        local picName = "BtnCancleSmall.png"
        local picNameDown = "BtnCancleSmall_Down.png"
        if self.isBossFu==true then
            picName = "BtnRecharge.png"
            picNameDown = "BtnRecharge_Down.png"
        end
        self.challengeBtn = GetButtonItem(picName,picNameDown,picNameDown,challengeHandler,1,getlocal("alliance_challenge_fight"),25)
        local spScale=1
        self.challengeBtn:setScale(spScale)
        local challengeMenu = CCMenu:createWithItem(self.challengeBtn)
        if self.isBossFu==true then
            challengeMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.challengeBtn:getContentSize().height/2+25))
        else
            challengeMenu:setPosition(ccp(self.bgLayer:getContentSize().width-self.challengeBtn:getContentSize().width/2*spScale-10,self.challengeBtn:getContentSize().height/2+20))
        end
        challengeMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        self.bgLayer:addChild(challengeMenu,2)
    end
    if fubenVo.attackCount>=attackMaxNum then
        self.challengeBtn:setEnabled(false)
    else
        self.challengeBtn:setEnabled(true)
    end

    if self.degreeLb then
        local lv=allianceFubenVoApi:getAllianceBossKillCount()
        self.degreeLb:setString(getlocal("alliance_boss_degree",{getlocal("alliance_boss_checkpoint",{lv+1})}))
    end

    if self.isBossFu==true and tonumber(self.allianceBossHp)<=0 then
        self.challengeBtn:setEnabled(false)
    end
    if self.attackNumLabel==nil then
        self.attackNumLabel=GetTTFLabel(getlocal("alliance_fuben_attack_num",{fubenVo.attackCount,attackMaxNum}),G_t11)
        if self.isBossFu==true then
            self.attackNumLabel:setAnchorPoint(ccp(0.5,0.5))
            self.attackNumLabel:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.challengeBtn:getPositionY()+self.challengeBtn:getContentSize().height+40+self.attackNumLabel:getContentSize().height/2))
        else
            self.attackNumLabel:setAnchorPoint(ccp(0,0.5))
            self.attackNumLabel:setPosition(ccp(20,self.challengeBtn:getContentSize().height/2+10))
        end
        self.bgLayer:addChild(self.attackNumLabel,2)
    else
        self.attackNumLabel:setString(getlocal("alliance_fuben_attack_num",{fubenVo.attackCount,attackMaxNum}))
    end
end

function allianceFubenDialog:showBossDamageChangeLabel()
    if self and self.allianceBossSp then
      local tankWidth = self.allianceBossSp:getContentSize().width
      local tankHeight = self.allianceBossSp:getContentSize().height

      local bossNowHp = allianceFubenVoApi:getAllianceBossHp()
      if bossNowHp<self.allianceBossHp then
        local damage = self.allianceBossHp-bossNowHp
        self.allianceBossHp = bossNowHp
        local subLifeLb=GetBMLabel(-damage,G_FontSrc,20)
        subLifeLb:setAnchorPoint(ccp(0.5,0.5))
        subLifeLb:setPosition(tankWidth/2,tankHeight/2)
        self.allianceBossSp:addChild(subLifeLb)
        local function subMvEnd()
          if subLifeLb then
            subLifeLb:removeFromParentAndCleanup(true)
            subLifeLb=nil
          end
        end
        local subMvTo=CCMoveTo:create(0.2,ccp(tankWidth/2,tankHeight/2))
        local delayTime=CCDelayTime:create(0.3)
        local subMvTo2=CCMoveTo:create(0.4,ccp(tankWidth/2,tankHeight))
        local  subfunc=CCCallFuncN:create(subMvEnd)
        local fadeOut=CCFadeTo:create(0.4,0)
        local fadeArr=CCArray:create()
        fadeArr:addObject(subMvTo2)
        fadeArr:addObject(fadeOut)
        local spawn=CCSpawn:create(fadeArr)
        local acArr=CCArray:create()
        acArr:addObject(subMvTo)
        local wzScaleTo=CCScaleTo:create(0.2,1.5)
        local wzScaleBack=CCScaleTo:create(0.2,1.1)
        acArr:addObject(wzScaleTo)
        acArr:addObject(wzScaleBack)
        acArr:addObject(delayTime)
        acArr:addObject(spawn)
        acArr:addObject(subfunc)
        local  subseq=CCSequence:create(acArr)
        subLifeLb:runAction(subseq)
      end
    end
end

function allianceFubenDialog:refreshBossDamage()
    if self and self.bossHpLb and self.bossHpProcessSp then
        local curHp=allianceFubenVoApi:getAllianceBossHp()
        local maxHp=allianceFubenVoApi:getBossMaxHp()
        local percent=0
        if maxHp>0 then
            percent=(curHp/maxHp)*100
            percent=string.format("%4.2f",percent)
        end
        self.bossHpProcessSp:setPercentage(percent)
        self.bossHpLb:setString(percent.."%")
    end
end

function allianceFubenDialog:tick()
    if self and self.bgLayer then
        if allianceFubenVoApi:getFlag(2)==0 or allianceFubenVoApi:isRefreshData()==true then
            if self.tv then
                self.tv:reloadData()
            end
            self:doUserHandler()
            allianceFubenVoApi:setFlag(2,1)
        end
        --处理副本boss复活
        local state,lefttime=allianceFubenVoApi:getFubenBossState()
        if self.timeLb then
            if state==2 and tonumber(lefttime)>0 then
                self.timeLb:setVisible(true)
                self.timeLb:setString(getlocal("alliance_boss_back",{lefttime.."s"}))
            else
                self.timeLb:setVisible(false)
            end
        end
    end
end

--点击了cell或cell上某个按钮
function allianceFubenDialog:cellClick(idx)

end

function allianceFubenDialog:dispose()
    eventDispatcher:removeEventListener("allianceBossFuben.damageChanged",self.damageChangedListener)
    G_AllianceDialogTb["allianceFubenDialog"]=nil
    self.useBtnTab=nil
    self.cancelBtnTab=nil
    self.usePropTab=nil
    self.challengeBtn=nil
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    if self.isBossFu==true then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acOpenYear.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/acOpenYear.png")

        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("ship/t99999Image.plist")
    end
    self.isBossFu=false
    self.allianceBossSp=nil
    self.allianceBossHp=0
    self.damageChangedListener=nil
    self.bossHpProcessSp=nil
    self.bossHpLb=nil
    self.timeLb=nil
    self.degreeLb=nil
    self=nil
end








