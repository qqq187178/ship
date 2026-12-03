acSweetTroubleTab1 ={}
function acSweetTroubleTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.touchDialogBg=nil
    self.tv=nil
    self.middleBg=nil
    self.downBg=nil
    self.isToday =nil
    self.bgimage =nil
    self.dialog =nil
    self.firstRecharLabel=nil
    return nc;

end

function acSweetTroubleTab1:init(layerNum)
    self.isToday =acSweetTroubleVoApi:isToday()
    if acSweetTroubleVoApi:isToday() ==true then
        acSweetTroubleVoApi:setIsCrossToday(false)
    end
    self.bgLayer=CCLayer:create()
    self.layerNum = layerNum

    self:initTableView()

    return self.bgLayer
end

function acSweetTroubleTab1:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    local function click(hd,fn,idx)
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bigBg = CCSprite:create("public/halloweenBg.jpg");
    bigBg:setScaleX((G_VisibleSizeWidth-42)/bigBg:getContentSize().width)
    bigBg:setScaleY((G_VisibleSizeHeight-186)/bigBg:getContentSize().height)
    bigBg:ignoreAnchorPointForPosition(false)
    bigBg:setOpacity(150)
    bigBg:setAnchorPoint(ccp(0.5,0.5))
    bigBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5-68))
    self.bgLayer:addChild(bigBg)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    local function callBack(...)
         return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSize.height-190),nil)-- -200
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,30))--40
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)--120

end

function acSweetTroubleTab1:eventHandler( handler,fn,idx,cel )
  local cellW = G_VisibleSizeWidth-42
  local cellH = G_VisibleSizeHeight
  local bkgH = 200
    if G_isIphone5()==false and G_isIphoneX() == false then
        cellH = cellH+300
    end
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(cellW,cellH)-- -100
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    self:initUpBg(cell,cellW,cellH,bkgH)
    self:initDownBg(cell,cellW,cellH,bkgH)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acSweetTroubleTab1:initUpBg(cell,cellW,cellH,bkgH)
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),28)
    acLabel:setAnchorPoint(ccp(0.5,1))
    acLabel:setPosition(ccp(G_VisibleSizeWidth*0.5,cellH))
    cell:addChild(acLabel)

    local acVo = acSweetTroubleVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(timeStr,28)
    messageLabel:setAnchorPoint(ccp(0.5,1))
    messageLabel:setPosition(ccp(acLabel:getPositionX(), cellH-35))
    cell:addChild(messageLabel)

    local function infoFun()
        self:openInfo()
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",infoFun,1,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,1))
    menuItemDesc:setScale(0.8)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-2)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth-35,cellH-15))
    cell:addChild(menuDesc)


    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end

        PlayEffect(audioCfg.mouseClick)
        if tag == 1 then
            
        elseif tag ==2 then
            if acSweetTroubleVoApi:getRecvedSnatReward( ) ==0 then
                G_goToDialog("pp",self.layerNum,true)
            end
        elseif tag ==3 then
            --第一个领奖动画
            if acSweetTroubleVoApi:getRecvedSnatReward() ==0 then
                local function callback(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        if sData.data and sData.data.halloween and  sData.data.halloween.swr==1 then
                            acSweetTroubleVoApi:setRecvedSnatReward()
                            --播放动画
                            self.tv:reloadData() --"BlackAlphaBg.png"
                            local paramTab={}
                            paramTab.functionStr="halloween"
                            paramTab.addStr="i_also_want"
                            local shwoMessage = getlocal("activity_sweettrouble_chatShow",{G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),getlocal("activity_halloween_title"),getlocal("sample_prop_name_893")})
                            chatVoApi:sendSystemMessage(shwoMessage,paramTab)
                            local params = {key="activity_sweettrouble_chatShow",param={{playerVoApi:getPlayerName(),1},{"activity_halloween_title",2},{"sample_prop_name_893",5}}}
                            chatVoApi:sendUpdateMessage(41,params)
                            self:displayGetReward(1)

                            local award = FormatItem(acSweetTroubleVoApi:getAsReward())[1]
                            G_addPlayerAward(award.type,award.key,award.id,award.num)
                        end
                    end
                end
                socketHelper:halloweenReward("swreward",callback)
            end
        elseif tag ==4 then 
            --称号
            if acSweetTroubleVoApi:getCropedReward( ) ==0 then
                local function callback(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        if sData.data and sData.data.halloween and  sData.data.halloween.pcr==1 then
                            acSweetTroubleVoApi:setCropedReward()
                            --播放动画
                            self.tv:reloadData()
                            -- self:displayGetReward(2)

                            local award = FormatItem(acSweetTroubleVoApi:getCropReward())[1]
                            G_addPlayerAward(award.type,award.key,award.id,award.num)
                            local award2 = FormatItem(acSweetTroubleVoApi:getCropReward(),nil,true)
                            G_showRewardTip(award2,true)
                        end
                    end
                end
                socketHelper:halloweenReward("plantreward",callback)
            end
        end
    end
    
    local strSize2 = 18
    local strSize3 = 30
    local needHeightPos = 0
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strSize2 =25
        strSize3 =40
        -- needHeightPos =0
    end

    local function cellClick(hd,fn,idx)
    end
    if base.gxh ==1 then
        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscItemBg.png",CCRect(40, 70, 10, 10),cellClick)
        backSprie:setContentSize(CCSizeMake(cellW, bkgH))--116
        backSprie:setAnchorPoint(ccp(0,1))
        backSprie:setPosition(ccp(20,cellH-80))
        cell:addChild(backSprie) 

        local headPic = CCSprite:createWithSpriteFrameName("hero_icon_132.png")
        headPic:setScale(120 / headPic:getContentSize().width)
        headPic:setPosition(ccp(10,bkgH*0.5))
        headPic:setAnchorPoint(ccp(0,0.5))
        backSprie:addChild(headPic)

        -- local particleS = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
        -- particleS:setPositionType(kCCPositionTypeFree)
        -- particleS:setPosition(ccp(70,70))
        -- particleS:setScale(1.2)
        -- particleS:setAutoRemoveOnFinish(true) -- 自动移除
        -- backSprie:addChild(particleS,12)

        local frSize = 20
        if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
            frSize =28
        end

        local headTitleLab = GetTTFLabel(getlocal("player_title_name_headImg"),frSize)
        headTitleLab:setAnchorPoint(ccp(0,1))
        headTitleLab:setPosition(ccp(20,bkgH-5))
        headTitleLab:setColor(G_ColorYellowPro)
        backSprie:addChild(headTitleLab)

        local needSnatchCouts = acSweetTroubleVoApi:getAsCounts()
        local upShowStrWrap = GetTTFLabelWrap(getlocal("activity_sweettrouble_upShowStr",{needSnatchCouts}),strSize2,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        upShowStrWrap:setAnchorPoint(ccp(0,0.5))
        upShowStrWrap:setPosition(ccp(125,bkgH*0.5-15))
        backSprie:addChild(upShowStrWrap)
     
        local gotoBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",touch,2,getlocal("activity_heartOfIron_goto"),25)
        gotoBtn:setAnchorPoint(ccp(1,0.5))
        gotoBtn:setScale(0.8)
        local gotoMenu=CCMenu:createWithItem(gotoBtn)
        gotoMenu:setPosition(ccp(cellW-10,bkgH*0.5-10))
        gotoMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(gotoMenu)

        local gotoRecevBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",touch,3,getlocal("newGiftsReward"),25)
        gotoRecevBtn:setAnchorPoint(ccp(1,0.5))
        gotoRecevBtn:setScale(0.8)
        local gotoRecevMenu=CCMenu:createWithItem(gotoRecevBtn)
        gotoRecevMenu:setPosition(ccp(gotoMenu:getPositionX(),gotoMenu:getPositionY()))
        gotoRecevMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(gotoRecevMenu)

        local snatchedCounts = acSweetTroubleVoApi:getSnatchedCounts()
        if snatchedCounts >needSnatchCouts then
            snatchedCounts = needSnatchCouts
        end
        local snatchCounts = GetTTFLabelWrap(getlocal("activity_sweettrouble_snatchCounts",{snatchedCounts,needSnatchCouts}),strSize2,CCSizeMake(gotoMenu:getContentSize().width+50,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
        snatchCounts:setAnchorPoint(ccp(1,1))
        snatchCounts:setPosition(ccp(gotoMenu:getPositionX(),bkgH-5))
        backSprie:addChild(snatchCounts)

        if needSnatchCouts <= snatchedCounts and acSweetTroubleVoApi:getRecvedSnatReward() ==0 then
            gotoBtn:setVisible(false)
            gotoRecevBtn:setVisible(true)
            snatchCounts:setVisible(false)
        else
            gotoRecevBtn:setVisible(false)
            gotoBtn:setVisible(true)
        end
        if acSweetTroubleVoApi:getRecvedSnatReward() ==1 then
            gotoRecevBtn:setVisible(true)
            gotoRecevBtn:setEnabled(false)
            snatchCounts:setVisible(false)
        end

        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscItemBg.png",CCRect(40, 70, 10, 10),cellClick)
        backSprie:setContentSize(CCSizeMake(cellW, bkgH))--116
        backSprie:setAnchorPoint(ccp(0,1))
        backSprie:setPosition(ccp(20,cellH-bkgH-85))
        cell:addChild(backSprie)

        local getTitle = GetTTFLabel(getlocal("player_title_name_11"),frSize)
        getTitle:setAnchorPoint(ccp(0,1))
        getTitle:setPosition(ccp(20,bkgH-5))
        getTitle:setColor(G_ColorYellowPro)
        backSprie:addChild(getTitle)    


        local function touchReward()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                local award = FormatItem(acSweetTroubleVoApi:getShowLists(),nil,true)
                require "luascript/script/game/scene/gamedialog/activityAndNote/acChunjiepanshengSmallDialog"
                local sd=acChunjiepanshengSmallDialog:new()
                sd:init(true,true,self.layerNum+1,getlocal("player_title_name_11"),"TankInforPanel.png",CCSizeMake(500,570),CCRect(130, 50, 1, 1),award)
            end
        end
        local head2Pic = LuaCCSprite:createWithSpriteFrameName("giftBox.png",touchReward)
        head2Pic:setScale(100 / head2Pic:getContentSize().width)
        head2Pic:setTouchPriority(-(self.layerNum-1)*20-2)
        head2Pic:setPosition(ccp(10,bkgH*0.5-20))
        head2Pic:setAnchorPoint(ccp(0,0.5))
        backSprie:addChild(head2Pic)

        local needCropCounts = acSweetTroubleVoApi:getCropCounts()
        local upTwoStr = GetTTFLabelWrap(getlocal("activity_sweettrouble_upShowTwoStr",{needCropCounts}),strSize2,CCSizeMake(cellW*0.5,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        upTwoStr:setAnchorPoint(ccp(0,0.5))
        upTwoStr:setPosition(ccp(120,bkgH*0.5-15))
        backSprie:addChild(upTwoStr) 

        local recevBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",touch,4,getlocal("newGiftsReward"),25)
        recevBtn:setAnchorPoint(ccp(1,0.5))
        recevBtn:setScale(0.8)
        local recevMenu=CCMenu:createWithItem(recevBtn)
        recevMenu:setPosition(ccp(cellW-10,bkgH*0.5-10))
        recevMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        recevBtn:setEnabled(false)
        backSprie:addChild(recevMenu)
        -- self.drawBtn = recevBtn

        local cropedCounts = acSweetTroubleVoApi:getCropedCounts()
        if needCropCounts < cropedCounts then
            cropedCounts = needCropCounts
        end
        local cropCounts = GetTTFLabelWrap(getlocal("activity_sweettrouble_cropCounts",{cropedCounts,needCropCounts}),strSize2,CCSizeMake(recevMenu:getContentSize().width+50,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
        cropCounts:setAnchorPoint(ccp(1,1))
        cropCounts:setPosition(ccp(recevMenu:getPositionX(), bkgH-5))
        -- self.drawLab = cropCounts
        backSprie:addChild(cropCounts)
        if tonumber(needCropCounts) <=tonumber(cropedCounts) and acSweetTroubleVoApi:getCropedReward( ) == 0 then
            recevBtn:setEnabled(true)
            cropCounts:setVisible(true)
        elseif acSweetTroubleVoApi:getCropedReward( ) ==1 then
            recevBtn:setEnabled(false)
            cropCounts:setVisible(false)
        end

    end
end

function acSweetTroubleTab1:initDownBg(cell,cellW,cellH,bkgH)
    local strSizeD2 = 22
    local frSize = 18
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strSizeD2 =28
        frSize =25
    end

    local bgSer = 0.3
    local bgDownSer = 0.3
    local needBgAddHeight = 165
    if G_isIphone5() == true or G_isIphoneX() == true then
        bgSer =0.2
        bgDownSer =0.4
        needBgAddHeight= -60
    end
    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end

        PlayEffect(audioCfg.mouseClick)
        if tag == 1 then
            if acSweetTroubleVoApi:getCountsByDay() >0 then
                local function callback(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        if sData.data and sData.data.halloween.dc and sData.data.halloween.drc and sData.data.halloween.tg then
                            acSweetTroubleVoApi:setFirstAllCounts(sData.data.halloween.dc )
                            acSweetTroubleVoApi:setFirstRecvedCounts( sData.data.halloween.drc)
                            acSweetTroubleVoApi:setTgSeedTab( sData.data.halloween.tg )
                            print("飘板提示首充领奖信息---------")
                            self.tv:reloadData()
                             local rewardTab = acSweetTroubleVoApi:getTotalRewardShowTab(1)
                            for k,v in pairs(rewardTab) do

                                    -- print("v.type, v.key, v.id,tonumber(v.num)",v.type, v.key, v.id,tonumber(v.num))
                                    G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
                                    
                            end
                            G_showRewardTip(rewardTab)
                        end
                    end
                end
                socketHelper:halloweenReward("dayreward",callback)
            end
        elseif tag ==2 then
            -- print("second get reward !!!!!!")
            local idxs =  acSweetTroubleVoApi:getCountsByTotal( )
            if acSweetTroubleVoApi:getCountsByTotal() >0 then
                local function callback(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        if sData.data and sData.data.halloween.c and sData.data.halloween.num and sData.data.halloween.c then
                            print("飘板提示累计充值领奖信息---------")
                            acSweetTroubleVoApi:setAllgolds(sData.data.halloween.num )
                            acSweetTroubleVoApi:setRecvedGoldsCounts(sData.data.halloween.c )
                            if sData.data.halloween.tg then
                                acSweetTroubleVoApi:setTgSeedTab( sData.data.halloween.tg )
                            end
                            self.tv:reloadData()
                            local rewardTab = acSweetTroubleVoApi:getTotalRewardShowTab(2)
                            for k,v in pairs(rewardTab) do
                                v.num = tonumber(v.num)*idxs
                                    G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
                            end
                            G_showRewardTip(rewardTab)
                        end
                    end
                end
                socketHelper:halloweenReward("totalreward",callback)
            end
        elseif tag ==3 then
            -- print(" go to recharge!!!!!")
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end
    end

    local function click(hd,fn,idx)
    end
    self.middleBg =LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscItemBg.png",CCRect(40, 70, 10, 10),click)
    self.middleBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 44,G_VisibleSizeHeight*bgSer+20))
    self.middleBg:ignoreAnchorPointForPosition(false)
    self.middleBg:setAnchorPoint(ccp(0.5,1))
    -- self.middleBg:setOpacity(150)
    self.middleBg:setPosition(ccp(G_VisibleSizeWidth*0.5,cellH-bkgH*2-90))
    cell:addChild(self.middleBg)

    local middleTitle = GetTTFLabel(getlocal("activity_sweettrouble_firstRecharge"),28)
    middleTitle:setAnchorPoint(ccp(0,1))
    middleTitle:setPosition(ccp(20,self.middleBg:getContentSize().height-5))
    middleTitle:setColor(G_ColorYellowPro)
    self.middleBg:addChild(middleTitle) 

    local middleShow = acSweetTroubleVoApi:getTotalRewardShowTab(1)
    local len = SizeOfTable(middleShow)
    for i=1,len do
        local function callFun()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            end
            return false
        end
        
        local middlePic = G_getItemIcon(middleShow[i],100,true,self.layerNum+1,callFun,nil,nil,nil,nil,true)
        middlePic:setTouchPriority(-(self.layerNum-1)*20-2)
        local needWidth = self.middleBg:getContentSize().width*0.14*i+self.middleBg:getContentSize().width*0.1*(i-1)
        local needHeight = self.middleBg:getContentSize().height*0.6-10
        middlePic:setPosition(ccp(self.middleBg:getContentSize().width*0.14*i+self.middleBg:getContentSize().width*0.1*(i-1),self.middleBg:getContentSize().height*0.6-10))
        middlePic:setAnchorPoint(ccp(0.5,0.5))
        self.middleBg:addChild(middlePic)
    end

    local countsByDay = acSweetTroubleVoApi:getCountsByDay()
    local canRecCountsStr = GetTTFLabelWrap(getlocal("activity_sweettrouble_canRecCountsStr",{countsByDay}),frSize,CCSizeMake(self.middleBg:getContentSize().width*0.65-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    canRecCountsStr:setAnchorPoint(ccp(0,0.5))
    canRecCountsStr:setPosition(ccp(25,30))
    canRecCountsStr:setTag(221)
    self.middleBg:addChild(canRecCountsStr)

    self.firstRecharLabel=GetTTFLabelWrap(getlocal("activity_sweettrouble_noFirst"),frSize,CCSizeMake(self.middleBg:getContentSize().width*0.65-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.firstRecharLabel:setAnchorPoint(ccp(0,0.5))
    self.firstRecharLabel:setPosition(ccp(25,60))
    self.middleBg:addChild(self.firstRecharLabel)

    local isCross = acSweetTroubleVoApi:getIsCrossToday()
    if isCross then
        self.firstRecharLabel:setVisible(true)
    else
        self.firstRecharLabel:setVisible(false)
    end
    local recevBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",touch,1,getlocal("newGiftsReward"),25)
    recevBtn:setAnchorPoint(ccp(1,0))
    recevBtn:setScale(0.8)
    local recevMenu=CCMenu:createWithItem(recevBtn)
    recevMenu:setPosition(ccp(self.middleBg:getContentSize().width-10,5))
    recevMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    recevMenu:setTag(222)
    self.middleBg:addChild(recevMenu)
    if countsByDay > 0 then
        recevBtn:setEnabled(true)
    else
        recevBtn:setEnabled(false)
    end

    self.downBg =LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscItemBg.png",CCRect(40, 70, 10, 10),click)
    self.downBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 44,G_VisibleSizeHeight*bgSer+20))
    self.downBg:ignoreAnchorPointForPosition(false)
    self.downBg:setAnchorPoint(ccp(0.5,1))
    self.downBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*bgDownSer+needBgAddHeight))
    cell:addChild(self.downBg)

    local titleSize = 20
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        titleSize =28
    end
    local needCost = acSweetTroubleVoApi:getNeedCost()
    local downTitle = GetTTFLabel(getlocal("activity_sweettrouble_secondRecharge",{needCost}),titleSize)
    downTitle:setAnchorPoint(ccp(0,1))
    downTitle:setPosition(ccp(20,self.downBg:getContentSize().height-5))
    downTitle:setColor(G_ColorYellowPro)
    self.downBg:addChild(downTitle) 

    local totalShow = acSweetTroubleVoApi:getTotalRewardShowTab(2)
    local len = SizeOfTable(middleShow)
    for i=1,len do
        local function callFun()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            end
            return false
        end
        downPic = G_getItemIcon(totalShow[i],100,true,self.layerNum+1,callFun,nil,nil,nil,nil,true)
        downPic:setTouchPriority(-(self.layerNum-1)*20-2)
        downPic:setPosition(ccp(self.downBg:getContentSize().width*0.14*i+self.downBg:getContentSize().width*0.1*(i-1),self.downBg:getContentSize().height*0.6-10))
        downPic:setAnchorPoint(ccp(0.5,0.5))
        self.downBg:addChild(downPic)
    end

    local countsByTotal = acSweetTroubleVoApi:getCountsByTotal()
    local lastRecCountsStr = GetTTFLabelWrap(getlocal("activity_sweettrouble_canRecCountsStr",{countsByTotal}),frSize,CCSizeMake(self.downBg:getContentSize().width*0.65,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    lastRecCountsStr:setAnchorPoint(ccp(0,0.5))
    lastRecCountsStr:setPosition(ccp(25,30))
    lastRecCountsStr:setTag(223)
    self.downBg:addChild(lastRecCountsStr)

    local recevBtn2=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",touch,2,getlocal("newGiftsReward"),25)
    recevBtn2:setAnchorPoint(ccp(1,0))
    recevBtn2:setScale(0.8)
    local recevMenu2=CCMenu:createWithItem(recevBtn2)
    recevMenu2:setPosition(ccp(self.downBg:getContentSize().width-10,5))
    recevMenu2:setTouchPriority(-(self.layerNum-1)*20-2)
    recevMenu2:setTag(224)
    self.downBg:addChild(recevMenu2)
    if countsByTotal > 0 then
        recevBtn2:setEnabled(true)
    else
        recevBtn2:setEnabled(false)
    end

    local rechargeNum = acSweetTroubleVoApi:getAllgolds()
    local pieceNeed = needCost
    if rechargeNum>= needCost then
        if rechargeNum >= pieceNeed* acSweetTroubleVoApi:getRecvedGoldsCounts() +pieceNeed then
            rechargeNum= rechargeNum%pieceNeed
        else
            rechargeNum =rechargeNum-pieceNeed* acSweetTroubleVoApi:getRecvedGoldsCounts()
        end
    end
    local percentStr = rechargeNum.."/"..pieceNeed
    local percent = rechargeNum/pieceNeed*100
    if percent>needCost then
        percent =needCost
    end
    local proScaleX=0.9
    local proScaleY = 1.1
    local progress=nil
    if progress ==nil then
        AddProgramTimer(self.downBg,ccp(25,60),225,226,percentStr,"player_barBgYellow.png","player_barYellow.png",227,proScaleX,proScaleY)--225 前面图片 226 数字 227 背景图片
        progress =self.downBg:getChildByTag(225)
        local progressBg = self.downBg:getChildByTag(227)
        progress:setAnchorPoint(ccp(0,0.5))
        progressBg:setAnchorPoint(ccp(0,0.5))
        progress =tolua.cast(progress,"CCProgressTimer")
    end
    progress:setPercentage(percent)
    tolua.cast(progress:getChildByTag(226),"CCLabelTTF"):setString(percentStr)

    rewardBtn =GetButtonItem("BtnRecharge.png","BtnRecharge.png","BtnRecharge.png",touch,3,getlocal("recharge"),25);
    rewardBtn:setScale(0.8)
    local rewardMenu=CCMenu:createWithItem(rewardBtn)
    rewardMenu:setPosition(ccp(self.downBg:getContentSize().width*0.5,-60))
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    self.downBg:addChild(rewardMenu)  

end

function acSweetTroubleTab1:updataUI()
    self.tv:reloadData()
end

function acSweetTroubleTab1:openInfo()
    local td=smallDialog:new()
    local tabStr = nil 
    tabStr ={"\n",getlocal("activity_sweettrouble_tip4"),"\n",getlocal("activity_sweettrouble_tip3"),"\n",getlocal("activity_sweettrouble_tip2"),"\n",getlocal("activity_sweettrouble_tip1"),"\n"}
    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,28,nil)
    sceneGame:addChild(dialog,self.layerNum+1)
end

function acSweetTroubleTab1:tick( )
    if acSweetTroubleVoApi:isChanData(1) ==true then
        acSweetTroubleVoApi:setChanData(1,false)
        acSweetTroubleVoApi:updateLastTime()
        self.isToday = acSweetTroubleVoApi:isToday()
        acSweetTroubleVoApi:setIsCrossToday(false)
        self.firstRecharLabel:setVisible(false)
        self.tv:reloadData()
    end

      local istoday = acSweetTroubleVoApi:isToday()
      if istoday ~= self.isToday then
        acSweetTroubleVoApi:setIsCrossToday(true)
        self.firstRecharLabel:setVisible(true)
        self.isToday = istoday
        self.tv:reloadData()
      end
end

function acSweetTroubleTab1:updata( )
    self.tv:reloadData()
    -- if base.gxh ==1 then 
    --     local needCropCounts = acSweetTroubleVoApi:getCropCounts()
    --     local cropedCounts = acSweetTroubleVoApi:getCropedCounts()
    --     if needCropCounts < cropedCounts then
    --         cropedCounts = needCropCounts
    --     end
    --     local recevBtn = self.drawBtn
    --     local cropCounts = self.drawLab
    --     local cropCountsBtn = tolua.cast(recevBtn:getChildByTag(4),"CCMenuItemSprite")
    --     cropCounts:setString(getlocal("activity_sweettrouble_cropCounts",{cropedCounts,needCropCounts}))
    --     if recevBtn and cropCountsBtn then
    --         if tonumber(needCropCounts) <=tonumber(cropedCounts) and acSweetTroubleVoApi:getCropedReward( ) == 0 then
    --             cropCountsBtn:setEnabled(true)
    --             cropCounts:setVisible(false)
    --         elseif acSweetTroubleVoApi:getCropedReward( ) ==1 then
    --             cropCountsBtn:setEnabled(false)
    --             cropCounts:setVisible(false)
    --         end
    --     end
    -- end
end
function acSweetTroubleTab1:displayGetReward(whiReward)--whiReward:1.头像 2.称号
    local function touchcallback( ... )
        
    end
    local reward = nil
    local rewardStr = nil
    if whiReward ==1 then
        rewardShow = "sweet_4.png"
        rewardStr ="sample_prop_name_893"
    elseif whiReward ==2 then
        rewardShow ="player_title_name_11"
    end

    self.bgimage = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchcallback)
    self.bgimage:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.bgLayer:addChild(self.bgimage,10)
    self.bgimage:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    self.bgimage:setTouchPriority(-(self.layerNum-1)*20-5)
    local node = CCNode:create()
    self.bgimage:addChild(node)
    node:setPosition(ccp(self.bgimage:getContentSize().width*0.5,self.bgimage:getContentSize().height*0.5))

    local lighticon = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
    if whiReward ==1 then
        node:addChild(lighticon)
    end
    lighticon:setPosition(ccp(0,0))
    lighticon:runAction(CCRepeatForever:create(CCRotateBy:create(0.5,40)))
    local icon = nil 
    local iconBg = nil
    local nbTitle = nil
    if whiReward ==1 then

        local iconBg = CCSprite:createWithSpriteFrameName("hero_icon_132.png")
        -- iconBg:setScale(100 / iconBg:getContentSize().width)
        iconBg:setPosition(ccp(0,20))
        node:addChild(iconBg)

        -- icon=CCSprite:createWithSpriteFrameName(rewardShow)
        -- iconBg:addChild(icon)
        -- icon:setPosition(getCenterPoint(iconBg))
        -- iconBg:setAnchorPoint(ccp(0.5,0.5))
        -- icon:setScale(100/icon:getContentSize().width)
    elseif whiReward ==2 then
        local nbTitle = GetTTFLabelWrap(getlocal(rewardShow),40,CCSizeMake(G_VisibleSizeWidth-65,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        nbTitle:setPosition(ccp(0,0))
        nbTitle:setColor(G_ColorYellowPro)
        node:addChild(nbTitle)    
    end
    local function callback( ... )
        local size = 25
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            size = 18
        end
        local label = nil 
        if whiReward == 1 then 
            label = GetTTFLabel(getlocal("activity_sweettrouble_snatchRec",{getlocal(rewardStr)}),size)
        elseif whiReward ==2 then
            label = GetTTFLabel(getlocal("activity_sweettrouble_nbTitleRec",{getlocal(rewardShow)}),size)
        end
        node:addChild(label)
        label:setPosition(ccp(0,-70))
        local function touch( ... )
                self.bgimage:removeFromParentAndCleanup(true)
                self.bgimage=nil
        end
        local btn = GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",touch,2,getlocal("confirm"),25)
        local menu = CCMenu:create()
        menu:addChild(btn)
        menu:setPosition(ccp(0,-150))
        node:addChild(menu)
    end
    local arr = CCArray:create()
    arr:addObject(CCScaleTo:create(0.3, 1.3))
    arr:addObject(CCScaleTo:create(0.3, 1.1))
    arr:addObject(CCCallFunc:create(callback))
    local action2 = CCSequence:create(arr)
    node:runAction(action2)
end


function acSweetTroubleTab1:dispose( )
    self.middleBg=nil
    self.downBg=nil
    self.touchDialogBg=nil
    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.isToday =nil
    self.bgimage=nil
    self.dialog =nil
    self.firstRecharLabel=nil
end
