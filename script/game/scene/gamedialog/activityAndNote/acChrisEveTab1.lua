acChrisEveTab1 ={}
function acChrisEveTab1:new(layerNum)
        local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=layerNum
    self.bgScaleW=nil
    self.bgScaleH=nil
    self.tv = nil
    self.tv2 =nil
    self.wholeBgSp =nil
    self.sendGiftBgTb ={}
    self.sendGiftTb ={}
    self.sendGiftPosTb ={}
    self.sendGiftMaskTb ={}
    self.sendGiftDataTb ={}
    self.lockTb ={}
    self.plusTb ={}
    self.sendGiftChooseInDialog =nil
    self.sendGiftUpMaskDialog =nil
    self.downBg =nil
    self.smallBgSpSize=nil
    self.awardPicTb ={}
    self.selectSp =nil
    self.chooseSM =nil
    self.returnBtn =nil
    self.giftChooseBtn =nil
    self.chooseFriendBtnTb ={}
    self.chooseFriBtnMenu =nil
    self.choosePaygetValueStr =nil
    self.choosePayStr =nil
    self.sendTimes=nil
    self.giftBox =nil
    self.giftBoxIdx =nil
    -- self.xPic =nil
    -- self.titleBg=nil
    self.smallBgTitleStr=nil
    self.sd= nil
    self.isToday =nil
    self.chooseStr1=nil
    self.chooseStr2=nil
    self.choosedTbStr={}
    self.lastNumsStrddd =nil
    self.isError=false
    return nc;

end
function acChrisEveTab1:dispose( )
    self.choosedTbStr=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.bgScaleW=nil
    self.bgScaleH=nil
    self.wholeBgSp =nil
    self.isError=false
    self.tv = nil
    self.tv2 =nil
    self.lastNumsStrddd =nil
    self.sendGiftBgTb =nil
    self.sendGiftTb =nil
    self.sendGiftPosTb =nil
    self.sendGiftMaskTb =nil
    self.sendGiftDataTb =nil
    self.lockTb =nil
    self.plusTb =nil
    self.sendGiftChooseInDialog =nil
    self.sendGiftUpMaskDialog =nil
    self.smallBgSpSize =nil
    self.downBg =nil
    self.awardPicTb =nil
    self.selectSp =nil
    self.chooseSM =nil
    self.returnBtn =nil
    self.giftChooseBtn =nil
    self.chooseFriendBtnTb =nil
    self.chooseFriBtnMenu  =nil
    self.choosePaygetValueStr =nil
    self.choosePayStr =nil
    self.sendTimes=nil
    self.giftBox =nil
    self.giftBoxIdx =nil
    -- self.xPic =nil
    -- self.titleBg=nil
    self.smallBgTitleStr =nil
    self.sd= nil
    self.isToday =nil
end

function acChrisEveTab1:init()
    self.lColor1 = G_ColorWhite
    self.lColor2 = ccc3(188,188,188)
    accessoryVoApi:refreshData()--配件需要手动刷新
    self.isToday =acChrisEveVoApi:isToday()
    self.bgLayer=CCLayer:create()
    self:initTableView()
    return self.bgLayer
end

function acChrisEveTab1:initTableView( )
    self.viewH = G_VisibleSizeHeight-80
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth ,self.viewH),nil)
    self.bgLayer:addChild(self.tv)
    self.tv:setPosition(ccp(0,0))
    self.tv:setAnchorPoint(ccp(0,0))
    self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
    self.tv:setMaxDisToBottomOrTop(120)
end

function acChrisEveTab1:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
       return 1
   elseif fn=="tableCellSizeForIndex" then

        return  CCSizeMake(G_VisibleSizeWidth,self.viewH)-- -100
       
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()

        local function touch( )
        end 
        self.wholeBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
        self.wholeBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,self.viewH))
        self.wholeBgSp:setAnchorPoint(ccp(0,0))
        self.wholeBgSp:setOpacity(0)
        self.wholeBgSp:setPosition(ccp(0,0))
        cell:addChild(self.wholeBgSp)

        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        self.wholeBgSp2 = CCScale9Sprite:create("public/chrisBgImageNew.jpg",CCRect(0,0,598,783),CCRect(1, 93, 1, 1))
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

        G_addSp(self.wholeBgSp2, ccp(0,-100), "acChrisEve_new_st.png", {anchorCcp=ccp(0,0)})

        -- self.wholeBgSp2=LuaCCScale9Sprite:createWithSpriteFrameName("chrisBgImage.jpg",CCRect(300, 113, 1, 1),touch)
        self.wholeBgSp2:setContentSize(CCSizeMake(G_VisibleSizeWidth,self.viewH))
        self.wholeBgSp2:setAnchorPoint(ccp(0,0))
        -- self.wholeBgSp2:setOpacity(0)
        self.wholeBgSp2:setPosition(ccp(0,0))
        -- cell:addChild(self.wholeBgSp2)

        -- self.bgScaleW=(G_VisibleSizeWidth)/self.wholeBgSp2:getContentSize().width
        -- self.bgScaleH=(self.viewH)/self.wholeBgSp2:getContentSize().height
        -- self.wholeBgSp2:setScaleX((G_VisibleSizeWidth)/self.wholeBgSp2:getContentSize().width)
        -- self.wholeBgSp2:setScaleY((self.viewH)/self.wholeBgSp2:getContentSize().height)

        -- self.wholeBgSp2:setAnchorPoint(ccp(0,0))
        -- self.wholeBgSp2:setPosition(ccp(0,0))
        self.wholeBgSp:addChild(self.wholeBgSp2)

        -- self:actionEye()

        self:initWholeSp(self.wholeBgSp)
       cell:autorelease()
       return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

function acChrisEveTab1:initWholeSp(bgDia)
    local strSize2 = G_getLS(22,18)
    local strSize3 = G_getLS(20,18)
    local strSize4 = G_getLS(20,18)

    local function touch33(tag,object)
        print("tag---->",tag)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then

            if tag>14 then
                self.sendGiftChooseInDialogMask:setPosition(ccp(0,0))--小板子遮罩
            end
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
            end

            if playerVoApi:getPlayerLevel()<30 and tag ~=1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_chrisEve_no30"),30)
                self.sendGiftChooseInDialogMask:setPosition(ccp(0,99999))
                do return end
            end

            if tag < 30 then
                acChrisEveVoApi:setClickTag(tag-20)
            end
            PlayEffect(audioCfg.mouseClick)
            if tag ==21 then
                local selectSpTb = acChrisEveVoApi:getSelectTb()
                local chosIdx = acChrisEveVoApi:getChooseRewardIdx()
                local selecidx = acChrisEveVoApi:getSelectIdx()
                if chosIdx ==nil or chosIdx ==0 or selecidx ==nil or selecidx ==0 then
                    --activity_chrisEve_noChooseGift
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_chrisEve_noChooseGift"),30)
                    self.sendGiftChooseInDialogMask:setPosition(ccp(0,99999))
                    do return end
                end
            elseif tag ==31 then --acChrisEveVoApi:setSureFriend(friendsTb[idx])
                local friendsTb = acChrisEveVoApi:getSureFriend()
                if friendsTb==nil or SizeOfTable(friendsTb)==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noChooseFriend"),30)
                    self.sendGiftChooseInDialogMask:setPosition(ccp(0,99999))
                    do return end
                end
            end
            if tag ==1 then
                -- print("tag----->",tag)
                self:openInfo()
            elseif tag >10 and tag <14 then

                acChrisEveVoApi:setChooseRewardIdx(tag-10)
                if self.tv2 then
                    acChrisEveVoApi:setSelectIdx()
                    self.awardPicTb ={}
                    self.tv2:setVisible(true)
                    self.tv2:reloadData()
                end
                self:sendGiftChooseInDialogAction(tag,bgDia)
                for i=1,3 do
                    if i ==tag-10 then
                    else
                        self.sendGiftMaskTb[i]:setVisible(false)
                        self.lockTb[i]:setVisible(true)
                        self.plusTb[i]:setVisible(false)
                        self.sendGiftMaskTb[i]:setPosition(ccp(self.sendGiftPosTb[i].x,self.sendGiftPosTb[i].y))
                        self.lockTb[i]:setPosition(ccp(self.sendGiftPosTb[i].x,self.sendGiftPosTb[i].y))
                    end
                end
                -- print("tag---110-->",tag)
            elseif tag >20 and tag <25 then
                print("tag1----->",tag)
                local function cancelF( )
                    if self.selectSp ~=nil then
                        self.selectSp:setVisible(false)
                        self.selectSp:removeFromParentAndCleanup(true)
                        self.selectSp=nil
                    end
                    -- self.selectSp =nil
                    for i=1,3 do
                        self.sendGiftMaskTb[i]:setVisible(false)
                        self.lockTb[i]:setVisible(false)
                        self.plusTb[i]:setVisible(true)
                        self.sendGiftMaskTb[i]:setPosition(ccp(self.sendGiftPosTb[i].x,self.sendGiftPosTb[i].y+9999))
                        self.lockTb[i]:setPosition(ccp(self.sendGiftPosTb[i].x,self.sendGiftPosTb[i].y+9999)) 
                    end

                    self.giftChooseBtn:setTag(21)
                    self.returnBtn:setTag(22)
                    self.chooseFriBtn:setEnabled(false)
                    self.sendGiftUpMaskDialog:setPosition(ccp(bgDia:getContentSize().width*0.5,bgDia:getContentSize().height+9999))
                end

                local function onFlipHandler2()
                    self.sendGiftChooseInDialogMask:setPosition(ccp(0,999999))--小板子遮罩
                    self.sendGiftUpMaskDialog:setPosition(ccp(bgDia:getContentSize().width*0.5,bgDia:getContentSize().height+9999))
                    if tag ==22 then
                        for i=1,3 do
                            self.sendGiftMaskTb[i]:setVisible(false)
                            self.lockTb[i]:setVisible(false)
                            self.plusTb[i]:setVisible(true)
                            self.sendGiftMaskTb[i]:setPosition(ccp(self.sendGiftPosTb[i].x,self.sendGiftPosTb[i].y+9999))
                            self.lockTb[i]:setPosition(ccp(self.sendGiftPosTb[i].x,self.sendGiftPosTb[i].y+9999)) 
                        end
                        acChrisEveVoApi:setSelectTb()
                        acChrisEveVoApi:setSelectIdx()
                        if self.selectSp ~=nil then
                            self.selectSp:setVisible(false)
                            self.selectSp:removeFromParentAndCleanup(true)
                            self.selectSp=nil
                        end
                    elseif tag ==21 then
                        local selectSpTb = acChrisEveVoApi:getSelectTb()
                        local chosIdx = acChrisEveVoApi:getChooseRewardIdx()
                        if self.selectSp ~=nil then
                            self.selectSp:removeFromParentAndCleanup(true)
                            self.selectSp =nil
                        end
                        self.selectSp =G_getItemIcon(selectSpTb,65,false,self.layerNum+1,cancelF)
                        -- self.selectSp:setScale(0.8)
                        self.selectSp:setTouchPriority(-(self.layerNum-1)*20-5)
                        self.selectSp:setScale((self.sendGiftMaskTb[chosIdx]:getContentSize().width-20)/self.selectSp:getContentSize().width*1.5)
                        self.selectSp:setPosition(ccp(self.sendGiftMaskTb[chosIdx]:getContentSize().width*0.5,self.sendGiftMaskTb[chosIdx]:getContentSize().height*0.5))
                        self.sendGiftMaskTb[chosIdx]:addChild(self.selectSp,99)

                        self.sendGiftMaskTb[chosIdx]:setVisible(true)
                        self.sendGiftMaskTb[chosIdx]:setPosition(ccp(self.sendGiftPosTb[chosIdx].x,self.sendGiftPosTb[chosIdx].y))
                        
                        local IconFault = CCSprite:createWithSpriteFrameName("IconFault.png")
                        IconFault:setAnchorPoint(ccp(0,1))
                        IconFault:setPosition(ccp(4,self.selectSp:getContentSize().height))
                        self.selectSp:addChild(IconFault,1)

                        self.giftChooseBtn:setTag(31)
                        self.returnBtn:setTag(32)
                        self.chooseFriBtn:setEnabled(true)
                    end
                    if self.tv2 then
                        self.tv2:reloadData()
                    end
                end
                local callFunc=CCCallFunc:create(onFlipHandler2)
                local moveby=CCMoveTo:create(0.5,ccp(bgDia:getContentSize().width*0.5,1-bgDia:getContentSize().height*0.67))
                local acArr=CCArray:create()
                acArr:addObject(moveby)
                acArr:addObject(callFunc)
                local seq=CCSequence:create(acArr)
                

                if tag ==22 then --返回
                    self.chooseGift:setColor(self.lColor2)
                    self.chooseFriend:setColor(self.lColor2)
                    self.choosePay:setColor(self.lColor2)
                    self.surePay:setColor(self.lColor2)
                    acChrisEveVoApi:setSelectIdx(0)
                    acChrisEveVoApi:setSelectTb()

                    self.rightPoint1:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
                    self.rightPoint2:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
                    self.rightPoint3:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
                    self.rightPoint4:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
                    
                    self.sendGiftChooseInDialog:runAction(seq)
                elseif tag ==21 then
                    local chosIdx = acChrisEveVoApi:getChooseRewardIdx()
                    local singleRewardTb,tbNums,lostGemsTbTop,inMyGiftTimesTb = acChrisEveVoApi:getWhiRewardTb(chosIdx)
                    local selecidx = acChrisEveVoApi:getSelectIdx()
                    local allSIdx = SizeOfTable(singleRewardTb)+1
                    -- print("selecidx------>",allSIdx,selecidx,allSIdx -selecidx)
                    if lostGemsTbTop[allSIdx-selecidx] <= inMyGiftTimesTb[allSIdx -selecidx] then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("sendTopStr"),30)
                        self.sendGiftChooseInDialogMask:setPosition(ccp(0,99999))
                            do return end
                    end
                    if acChrisEveVoApi:getSelectIdx() ==0 then-------------
                        do return end
                    else
                        self.sendGiftChooseInDialog:runAction(seq)
                    end
                end
            elseif tag ==25 then--好友按钮
                -- print("tag----->",tag)
                local function callbackList(fn,data)
                      local ret,sData=base:checkServerData(data)
                      if ret==true then
                            if sData and sData.data and sData.data.friends then
                                acChrisEveVoApi:setFriendTb(sData.data.friends)
                                local chooseFriendStr  = tolua.cast(self.giftChooseBtn:getChildByTag(21),"CCLabelTTF")
                                chooseFriendStr:setString(getlocal("rechargeGifts_giveLabel"))
                                for i=1,3 do
                                    local showTitle = tolua.cast(self.downBg:getChildByTag(10+i),"CCLabelTTF")
                                    showTitle:setVisible(true)
                                    self.friendSp:setVisible(true)
                                end

                                if self.tv2 then
                                    self.tv2:setVisible(true)
                                    self.tv2:reloadData()
                                end
                                -- print("in socket---tag>",tag)
                                self:sendGiftChooseInDialogAction(tag,bgDia)
                            else
                                --noFriends
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noFriends"),30)
                            end
                      end
                 end
                 socketHelper:friendsList(callbackList)
            
            elseif tag >30 and tag <35 then
                -- print("tag----->",tag)
                local function onFlipHandler30( )
                    tolua.cast(self.giftChooseBtn:getChildByTag(21),"CCLabelTTF"):setColor(G_ColorWhite)
                    self.sendGiftChooseInDialogMask:setPosition(ccp(0,999999))--

                    if tag ==32 then                        
                        self.sendGiftUpMaskDialog:setPosition(ccp(bgDia:getContentSize().width*0.5,bgDia:getContentSize().height+9999))
                    elseif tag ==31 then
                        if self.tv2 then
                            self.tv2:setVisible(true)
                            self.tv2:reloadData()
                        end
                        self:sendGiftChooseInDialogAction(31,bgDia)
                    end

                end

                local callFunc=CCCallFunc:create(onFlipHandler30)
                local moveby=CCMoveTo:create(0.5,ccp(bgDia:getContentSize().width*0.5,1-bgDia:getContentSize().height*0.67))
                local acArr=CCArray:create()
                acArr:addObject(moveby)
                acArr:addObject(callFunc)
                local seq=CCSequence:create(acArr)
                self.sendGiftChooseInDialog:runAction(seq)
                self.tv2:setVisible(false)
                if tag ==32 then
                    self.chooseGift:setColor(self.lColor1)
                    self.chooseFriend:setColor(self.lColor2)
                    self.choosePay:setColor(self.lColor2)
                    self.surePay:setColor(self.lColor2)
                    self.chooseFriendBtnTb ={}
                    self.choosedTbStr ={}
    --是否需要改变按钮文字 应该需要

                    self.rightPoint1:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab0.png"))
                    self.rightPoint2:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
                    self.rightPoint3:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
                    self.rightPoint4:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))

                    acChrisEveVoApi:setSureFriend()---
                elseif tag ==31 then

                    self.giftChooseBtn:setTag(41)
                    self.returnBtn:setTag(42)
                    acChrisEveVoApi:setClickTag(41)
                end
            elseif tag >40 and tag <45 then
                -- print("tag----->",tag)
                local function onFlipHandler40( )
                    self.sendGiftChooseInDialogMask:setPosition(ccp(0,99999))--小板子遮罩
                    -- self.sendGiftUpMaskDialog:setPosition(ccp(bgDia:getContentSize().width*0.5,bgDia:getContentSize().height+9999))
                    self.chooseGift:setColor(self.lColor2)
                    self.chooseFriend:setColor(self.lColor2)
                    self.choosePay:setColor(self.lColor1)
                    self.surePay:setColor(self.lColor2)

                    self.rightPoint1:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
                    self.rightPoint2:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
                    self.rightPoint3:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab0.png"))
                    self.rightPoint4:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))

                    if tag ==42 then
                        self.giftChooseBtn:setTag(31)
                        self.returnBtn:setTag(32)
                        acChrisEveVoApi:setClickTag(5)
                        for i=1,3 do
                            local showTitle = tolua.cast(self.downBg:getChildByTag(10+i),"CCLabelTTF")
                            showTitle:setVisible(true)
                            self.friendSp:setVisible(true)
                        end
                        if self.chooseFriendBtnTb and SizeOfTable(self.chooseFriendBtnTb)>0 then
                            self.chooseFriendBtnTb ={}
                            self.choosedTbStr ={}
                        end
                        if self.tv2 then
                            self.tv2:setVisible(true)
                            self.tv2:reloadData()
                        end
                        self:sendGiftChooseInDialogAction(25,bgDia)
                    elseif tag ==41 then
                        self.chooseGift:setColor(self.lColor2)
                        self.chooseFriend:setColor(self.lColor2)
                        self.choosePay:setColor(self.lColor2)
                        self.surePay:setColor(self.lColor2)
                        self.sendGiftUpMaskDialog:setPosition(ccp(bgDia:getContentSize().width*0.5,bgDia:getContentSize().height+9999))

                        self.chooseFriBtn:setEnabled(false)
                        self.chooseGift:setColor(self.lColor2)
                        self.chooseFriend:setColor(self.lColor2)
                        self.choosePay:setColor(self.lColor2)
                        self.surePay:setColor(self.lColor2)

                        self.rightPoint1:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
                        self.rightPoint2:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
                        self.rightPoint3:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
                        self.rightPoint4:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))

                        for i=1,3 do
                            self.sendGiftMaskTb[i]:setVisible(false)
                            self.lockTb[i]:setVisible(false)
                            self.plusTb[i]:setVisible(true)
                            self.sendGiftMaskTb[i]:setPosition(ccp(self.sendGiftPosTb[i].x,self.sendGiftPosTb[i].y+9999))
                            self.lockTb[i]:setPosition(ccp(self.sendGiftPosTb[i].x,self.sendGiftPosTb[i].y+9999)) 
                        end
                        acChrisEveVoApi:setSureFriend()
                        acChrisEveVoApi:setSelectTb()
                        acChrisEveVoApi:setSelectIdx()

                        if self.selectSp ~=nil then
                            self.selectSp:setVisible(false)
                            self.selectSp:removeFromParentAndCleanup(true)
                            self.selectSp =nil
                        end
                    end

                end

                local callFunc=CCCallFunc:create(onFlipHandler40)
                local moveby=CCMoveTo:create(0.5,ccp(bgDia:getContentSize().width*0.5,1-bgDia:getContentSize().height*0.67))
                local acArr=CCArray:create()
                acArr:addObject(moveby)
                acArr:addObject(callFunc)
                local seq=CCSequence:create(acArr)

                if tag ==42 then
                    self.chooseGift:setColor(self.lColor2)
                    self.chooseFriend:setColor(self.lColor2)
                    self.choosePay:setColor(self.lColor1)
                    self.surePay:setColor(self.lColor2)

                    self.rightPoint1:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
                    self.rightPoint2:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
                    self.rightPoint3:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab0.png"))
                    self.rightPoint4:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
    --是否需要改变按钮文字 应该需要
                    acChrisEveVoApi:setSureFriend()
                    self.sendGiftChooseInDialog:runAction(seq)
                    acChrisEveVoApi:setChoosePayType(3)
                elseif tag ==41 then
                    self.chooseGift:setColor(self.lColor2)
                    self.chooseFriend:setColor(self.lColor2)
                    self.choosePay:setColor(self.lColor2)
                    self.surePay:setColor(self.lColor1)

                    self.rightPoint1:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
                    self.rightPoint2:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
                    self.rightPoint3:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
                    self.rightPoint4:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab0.png"))


                    local chooseIdx = acChrisEveVoApi:getChooseRewardIdx()
                    local allDataTb = acChrisEveVoApi:getRewardTb( )
                    local singDataTb = allDataTb[chooseIdx]
                    local chooseType = acChrisEveVoApi:getChoosePayType()
                    local payNeedData = nil
                    local nowHas = nil
                    local needCostKey = nil
                    local sureDiaStr = nil
                    local giftData = acChrisEveVoApi:getWhiPayTb( )
                    -- print("giftData.index--->",giftData.index)
                    local tuid = acChrisEveVoApi:getTuid()
                    local friendTb =acChrisEveVoApi:getFriendTb()
                    local friendName =nil
                    for k,v in pairs(friendTb) do
                        if v.uid ==tuid then
                            friendName =v.nickname
                        end
                    end
                    local allGemsGost = giftData.p+giftData.g
                    if chooseType ==0 then --需要资源
                        local deData = giftData["n"]
                        for k,v in pairs(deData) do
                            for i,j in pairs(v) do
                                needCostKey =i
                                payNeedData =j
                            end
                            local costId = tonumber(RemoveFirstChar(needCostKey))
                            -- print("k--->",k,needCostKey,payNeedData,costId)
                            if k =="e" then
                                nowHas = accessoryVoApi:getShopPropNum()[needCostKey]
                                 acChrisEveVoApi:setCostType(k)
                            elseif k =="o" then
                                nowHas = tankVoApi:getTankCountByItemId(costId)
                            elseif k =="p" then
                                nowHas = bagVoApi:getItemNumId(costId)
                            -- elseif k =="h" then
                            end
                            
                        end
                        -- print("nowHas~~~~~payNeedData~~~~~",nowHas,payNeedData)
                        local formatPayTb = FormatItem(giftData["n"],false)[1]
                        if nowHas and nowHas< payNeedData then
                            
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noEnoughProperty",{formatPayTb.name}),30)
                            do return end
                        end
                        local awrdTb = FormatItem(giftData["r"],false)[1]
                        sureDiaStr =getlocal("toSendSurebyTypeStr1",{friendName,awrdTb.name,awrdTb.num,giftData.p,formatPayTb.name,formatPayTb.num})
                    elseif chooseType ==1 then
                        if playerVoApi:getGems() < giftData.g then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noEnoughGold"),30)
                                do return end
                        else
                            -- acChrisEveVoApi:setCostType(1)
                            local awrdTb = FormatItem(giftData["r"],false)[1]
                            sureDiaStr=getlocal("toSendSurebyTypeStr2",{friendName,awrdTb.name,awrdTb.num,allGemsGost})
                        end

                    else
                        ---------noChoosePayType
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noChoosePayType"),30)
                        do return end
                    end
                    if playerVoApi:getGems() < giftData.p then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_chrisEve_noGoldInChris"),30)
                                do return end
                    end

                    local sid = nil
                    for k,v in pairs(singDataTb) do
                        if v.index ==giftData.index then--chooseIdx
                            sid =acChrisEveVoApi:getWhiSid(chooseIdx,k)

                        end
                    end

                    local function sureHandler( )
                        local function sendRequestCallBack(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret ==true then
                                if sData and sData.data and sData.data.shengdanqianxi.s then
                                    acChrisEveVoApi:setSendGiftTimesTb(sData.data.shengdanqianxi.s)
                                end
                                if sData and sData.data and sData.data.shengdanqianxi.t then
                                    acChrisEveVoApi:setlastTime(sData.data.shengdanqianxi.t)
                                end
                                if sData and sData.data and sData.data.shengdanqianxi.v then
                                    acChrisEveVoApi:setLoveGems(sData.data.shengdanqianxi.v)
                                end
                                if sData and sData.data and sData.data.shengdanqianxi.ds then
                                    local topTimes = acChrisEveVoApi:getTopSendTime()
                                    acChrisEveVoApi:setSendAllTimes(sData.data.shengdanqianxi.ds)
                                    self.sendTimes:setString(getlocal("activity_chrisEve_sendTimes",{sData.data.shengdanqianxi.ds,topTimes}))
                                end
                                local chooseType = acChrisEveVoApi:getChoosePayType()
                                local curGems = playerVoApi:getGems()
                                -- print("chooseType---->",chooseType)
                                
                                if chooseType ==1 then
                                    -- print("chooseType-----curGems,allGemsGost,curGems-allGemsGost-----",chooseType,curGems,allGemsGost,curGems,allGemsGost)
                                    playerVoApi:setGems(curGems-allGemsGost)
                                elseif chooseType ==0 then
                                    playerVoApi:setGems(curGems-giftData.p)
                                end
                                if acChrisEveVoApi:getCostType() =="e" then--配件需要手动刷新
                                    accessoryVoApi:refreshData()
                                    local giftData = acChrisEveVoApi:getWhiPayTb()
                                end
                                self.giftChooseBtn:setTag(21)
                                self.returnBtn:setTag(22)
                                acChrisEveVoApi:setClickTag(0)
                                acChrisEveVoApi:setSureFriend()
                                local callFunc=CCCallFunc:create(onFlipHandler40)
                                local moveby=CCMoveTo:create(0.5,ccp(bgDia:getContentSize().width*0.5,1-bgDia:getContentSize().height*0.67))
                                local acArr=CCArray:create()
                                acArr:addObject(moveby)
                                acArr:addObject(callFunc)
                                local seq=CCSequence:create(acArr)
                                self.sendGiftChooseInDialog:runAction(seq)

                                --activity_chrisEve_sendGod
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_chrisEve_sendGod"),30)
                            else
                                local payTb = acChrisEveVoApi:getWhiPayTb( )
                                 self.sendGiftChooseInDialogMask:setPosition(ccp(0,99999))
                                 self.checkDownBtn:setVisible(false)
                                 acChrisEveVoApi:setChoosePayType(3)
                                 self.payTotalStr:setString(payTb.p) 
                            end
                            acChrisEveVoApi:setChoosePayType(3)
                        end
                        socketHelper:chrisEveSend(sendRequestCallBack,"send",chooseType,sid,tuid)
                    end 
                    local function cancelCallback( )
                        self.chooseGift:setColor(self.lColor2)
                        self.chooseFriend:setColor(self.lColor2)
                        self.choosePay:setColor(self.lColor1)
                        self.surePay:setColor(self.lColor2)

                        self.rightPoint1:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
                        self.rightPoint2:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
                        self.rightPoint3:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab0.png"))
                        self.rightPoint4:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
                    end 
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureHandler,getlocal("dialog_title_prompt"),sureDiaStr,nil,self.layerNum+1,nil,nil,cancelCallback)
                end
            end

        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
    end
    local function touch34(tag,object)
        print("in touch34----tag",tag)
        local function callbackAllRec(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret ==true then
                if sData.data and sData.data and sData.data.list then
                    acChrisEveVoApi:setRecGiftTb(sData.data.list)
                end        
                self.sd=acChrisEveSmallDialog:new(self.layerNum + 3)
                local dialog= self.sd:initTableView()
                sceneGame:addChild(dialog,self.layerNum + 3)

                local firT = acChrisEveVoApi:getFirstRecTime()
                local otherDat,maxNum =acChrisEveVoApi:getRecGiftTbNoName()
                local recIdx = 0
                if firT ==0  then
                    recIdx =1
                end
                recIdx =maxNum+recIdx
                self.giftBoxIdx:setString("*"..recIdx)
            end
        end
        socketHelper:chrisEveSend(callbackAllRec,"get")
    end

    local function nilFun()
    end
    local infoBkg = LuaCCScale9Sprite:createWithSpriteFrameName("acChrisEve_new_ubanner.png",CCRect(20, 20, 1, 1),nilFun)
    infoBkg:setTouchPriority(-(self.layerNum-3)*20-0)
    infoBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,222))
    infoBkg:setAnchorPoint(ccp(0,1))
    infoBkg:setPosition(ccp(0,bgDia:getContentSize().height-5))
    bgDia:addChild(infoBkg)

    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),strSize2)
    acLabel:setAnchorPoint(ccp(0.5,1))
    acLabel:setPosition(ccp(bgDia:getContentSize().width*0.5,bgDia:getContentSize().height-70))
    acLabel:setColor(G_ColorYellowPro)
    bgDia:addChild(acLabel)

    local acVo = acChrisEveVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt-86400)
    local messageLabel=GetTTFLabel(timeStr,strSize2)
    messageLabel:setAnchorPoint(ccp(0.5,1))
    messageLabel:setPosition(ccp(bgDia:getContentSize().width*0.5, bgDia:getContentSize().height-100))
    bgDia:addChild(messageLabel)

    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch33,1,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,1))
    menuItemDesc:setScale(0.9)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(bgDia:getContentSize().width-5,bgDia:getContentSize().height-95))
    bgDia:addChild(menuDesc,1)

    self.chooseFriBtn =GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",touch33,25,getlocal("activity_peijianhuzeng_selectFriend"),G_getLS(20,18))
    self.chooseFriBtn:setAnchorPoint(ccp(1,0))
    self.chooseFriBtnMenu=CCMenu:createWithItem(self.chooseFriBtn)
    self.chooseFriBtnMenu:setPosition(ccp(bgDia:getContentSize().width-20,230))
    self.chooseFriBtnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    bgDia:addChild(self.chooseFriBtnMenu,1) 

    local needPosHeight = messageLabel:getPositionY()-60
    local pointAddWidth = 110

    G_addSp(bgDia, ccp(G_getW(bgDia)*0.5,needPosHeight), "acChrisEve_new_timeline.png", {anchorCcp=ccp(0.5,0.5)})
    G_addSp(bgDia, ccp(G_getW(bgDia)*0.5,needPosHeight-40), "acChrisEve_new_line2.png", {anchorCcp=ccp(0.5,0.5)})

    local rightPoint1 = CCSprite:createWithSpriteFrameName("acChrisEve_new_tab1.png")
    rightPoint1:setAnchorPoint(ccp(0.5,0.5))
    rightPoint1:setPosition(ccp(85,needPosHeight))
    bgDia:addChild(rightPoint1,1)
    self.rightPoint1 = rightPoint1

    self.chooseGift = GetTTFLabelWrap(getlocal("activity_chrisEve_chooseGift"),strSize3,CCSizeMake(110,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.chooseGift:setAnchorPoint(ccp(0.5,0.5))
    self.chooseGift:setPosition(ccp(88,G_getH(rightPoint1)/2+3))
    rightPoint1:addChild(self.chooseGift,2)
    self.chooseGift:setColor(self.lColor2)

    
    local rightPoint2 = CCSprite:createWithSpriteFrameName("acChrisEve_new_tab1.png")
    rightPoint2:setAnchorPoint(ccp(0.5,0.5))
    rightPoint2:setPosition(ccp(240,needPosHeight))
    bgDia:addChild(rightPoint2,1)
    self.rightPoint2 = rightPoint2

    self.chooseFriend = GetTTFLabelWrap(getlocal("activity_chrisEve_chooseFriend"),strSize3,CCSizeMake(110,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.chooseFriend:setAnchorPoint(ccp(0.5,0.5))
    self.chooseFriend:setPosition(ccp(88,G_getH(rightPoint2)/2+3))
    rightPoint2:addChild(self.chooseFriend,2)
    self.chooseFriend:setColor(self.lColor2)


    local rightPoint3 = CCSprite:createWithSpriteFrameName("acChrisEve_new_tab1.png")
    rightPoint3:setAnchorPoint(ccp(0.5,0.5))
    rightPoint3:setPosition(ccp(400,needPosHeight))
    bgDia:addChild(rightPoint3,1)
    self.rightPoint3 = rightPoint3

    self.choosePay = GetTTFLabelWrap(getlocal("activity_chrisEve_choosePay"),strSize3,CCSizeMake(110,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.choosePay:setAnchorPoint(ccp(0.5,0.5))
    self.choosePay:setPosition(ccp(88,G_getH(rightPoint3)/2+3))
    rightPoint3:addChild(self.choosePay,2)
    self.choosePay:setColor(self.lColor2)


    local rightPoint4 = CCSprite:createWithSpriteFrameName("acChrisEve_new_tab1.png")
    rightPoint4:setAnchorPoint(ccp(0.5,0.5))
    rightPoint4:setPosition(ccp(555,needPosHeight))
    bgDia:addChild(rightPoint4,1)
    self.rightPoint4 = rightPoint4

    self.surePay = GetTTFLabelWrap(getlocal("activity_chrisEve_surePay"),strSize3,CCSizeMake(110,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.surePay:setAnchorPoint(ccp(0.5,0.5))
    self.surePay:setPosition(ccp(88,G_getH(rightPoint4)/2+3))
    rightPoint4:addChild(self.surePay,2)
    self.surePay:setColor(self.lColor2)

    local bgIconPosHeight = needPosHeight -150
    local posH =bgDia:getContentSize().height*0.4-100+280
    if G_isIphone5() == true or G_isIphoneX() == true then
        bgIconPosHeight = needPosHeight -150
        posH = bgDia:getContentSize().height*0.4 -150+280
    end
    --friendBtn.png

    -- self.giftBox =GetButtonItem("acChrisEve_award_icon.png","acChrisEve_award_icon.png","acChrisEve_award_icon.png",touch34,1,nil)
    -- self.giftBox:setAnchorPoint(ccp(0.5,0.5))
    -- local giftBoxMenu=CCMenu:createWithItem(self.giftBox)
    -- giftBoxMenu:setPosition(ccp(bgDia:getContentSize().width*0.7+20,posH))
    -- giftBoxMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    -- bgDia:addChild(giftBoxMenu,1) 

    self.rewardCenterBtnBg = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
    self.rewardCenterBtnBg:setScale(1.1)
    self.rewardCenterBtnBg:setOpacity(0)
    self.rewardCenterBtnBg:setAnchorPoint(ccp(0.5,0.5))
    -- lightSp:setPosition(getCenterPoint(boxSp))
    bgDia:addChild(self.rewardCenterBtnBg,1)
    self.rewardCenterBtnBg:setPosition(ccp(bgDia:getContentSize().width*0.7-10,posH-20))
    
    local oneParticle1 = CCParticleSystemQuad:create("public/rewardcenter1.plist")
    oneParticle1:setPositionType(kCCPositionTypeGrouped)
    oneParticle1:setPosition(ccp(self.rewardCenterBtnBg:getContentSize().width/2-5,self.rewardCenterBtnBg:getContentSize().height/2-25))
    self.rewardCenterBtnBg:addChild(oneParticle1,1)

    local oneParticle2 = CCParticleSystemQuad:create("public/rewardcenter2.plist")
    oneParticle2:setPositionType(kCCPositionTypeGrouped)
    oneParticle2:setPosition(ccp(self.rewardCenterBtnBg:getContentSize().width/2-5,self.rewardCenterBtnBg:getContentSize().height/2-25))
    self.rewardCenterBtnBg:addChild(oneParticle2,3)

    self.giftBox =GetButtonItem("acChrisEve_award_icon.png","acChrisEve_award_icon.png","acChrisEve_award_icon.png",touch34,1,nil)
    self.giftBox:setAnchorPoint(ccp(0.5,0.5))
    local giftBoxMenu=CCMenu:createWithItem(self.giftBox)
    giftBoxMenu:setPosition(ccp(self.rewardCenterBtnBg:getContentSize().width/2-5,self.rewardCenterBtnBg:getContentSize().height/2-5))
    giftBoxMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.rewardCenterBtnBg:addChild(giftBoxMenu,2) 

    -- self.rewardCenterBtn=GetButtonItem("acChrisEve_award_icon.png","acChrisEve_award_icon.png","acChrisEve_award_icon.png",touch34,1,nil)
    -- -- self.rewardCenterBtn:setScale(1.35/0.8)
    -- self.rewardCenterBtn:setAnchorPoint(ccp(0.5,0.5))
    -- -- self.rewardCenterBtn:setPosition(ccp(G_VisibleSizeWidth-self.rewardCenterBtn:getContentSize().width/2-120,330))
    -- self.rewardCenterBtn:setScale(0.8)
    -- self.rewardCenterBtn:setPosition(ccp(self.rewardCenterBtnBg:getContentSize().width/2-5,self.rewardCenterBtnBg:getContentSize().height/2-5))
    -- self.rewardCenterBtn:setIsSallow(true)
    -- self.rewardCenterBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    -- self.rewardCenterBtnBg:addChild(self.rewardCenterBtn,2);

    local time = 0.14
    local rotate1=CCRotateTo:create(time, 30)
    local rotate2=CCRotateTo:create(time, -30)
    local rotate3=CCRotateTo:create(time, 20)
    local rotate4=CCRotateTo:create(time, -20)
    local rotate5=CCRotateTo:create(time, 0)

    local delay=CCDelayTime:create(1)
    local acArr=CCArray:create()
    acArr:addObject(rotate1)
    acArr:addObject(rotate2)
    acArr:addObject(rotate3)
    acArr:addObject(rotate4)
    acArr:addObject(rotate5)
    acArr:addObject(delay)
    local seq=CCSequence:create(acArr)
    local repeatForever=CCRepeatForever:create(seq)
    self.giftBox:runAction(repeatForever)

------runAction------
    local time = 0.14
    local rotate1=CCRotateTo:create(time, 30)
    local rotate2=CCRotateTo:create(time, -30)
    local rotate3=CCRotateTo:create(time, 20)
    local rotate4=CCRotateTo:create(time, -20)
    local rotate5=CCRotateTo:create(time, 0)

    local delay=CCDelayTime:create(1)
    local acArr=CCArray:create()
    acArr:addObject(rotate1)
    acArr:addObject(rotate2)
    acArr:addObject(rotate3)
    acArr:addObject(rotate4)
    acArr:addObject(rotate5)
    acArr:addObject(delay)
    local seq=CCSequence:create(acArr)
    local repeatForever=CCRepeatForever:create(seq)
    self.giftBox:runAction(repeatForever)
-------

    local firT = acChrisEveVoApi:getFirstRecTime()
    local recList = acChrisEveVoApi:getRecGiftTb()
    local otherDat,maxNum =acChrisEveVoApi:getRecGiftTbNoName()
    local recIdx = 0
    if firT ==0  then
        recIdx =1
    end
    recIdx =maxNum+recIdx
    local posX = self.rewardCenterBtnBg:getContentSize().width*0.5+self.rewardCenterBtnBg:getPositionX()-20
    if recIdx > 10 then
        posX = posX-30
    end
    self.giftBoxIdx =GetBMLabel("*"..recIdx,G_FontAlliance)
    self.giftBoxIdx:setPosition(ccp(posX,posH-20))
    self.giftBoxIdx:setAnchorPoint(ccp(0,0.5))
    self.giftBoxIdx:setScale(0.5)
    bgDia:addChild(self.giftBoxIdx,1)

    local acVo = acChrisEveVoApi:getAcVo()
    if recIdx ==0 or base.serverTime > acVo.acEt -86400 then
        self.rewardCenterBtnBg:setVisible(false)
        -- self.xPic:setVisible(false)
        self.giftBoxIdx:setVisible(false)
    end

    local topTimes = acChrisEveVoApi:getTopSendTime( )
    local curSendTimes = acChrisEveVoApi:getSendAllTimes()
    self.sendTimes =GetTTFLabelWrap(getlocal("activity_chrisEve_sendTimes",{curSendTimes,topTimes}),strSize2,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.sendTimes:setColor(G_ColorOrange2)
    self.sendTimes:setAnchorPoint(ccp(0.5,0.5))
    self.sendTimes:setPosition(ccp(544,200))
    bgDia:addChild(self.sendTimes,1)
    local isToday = acChrisEveVoApi:isToday()
    if isToday ==false then
        acChrisEveVoApi:setSendAllTimes(0)
        local topTimes = acChrisEveVoApi:getTopSendTime( )
        local curSendTimes = acChrisEveVoApi:getSendAllTimes()
        self.sendTimes:setString(getlocal("activity_chrisEve_sendTimes",{curSendTimes,topTimes}))
    end
---------------------------------------------
    local function onHide()
        print("in mask~~~~~")
    end
    local showStr = {"ac_yrj_lb_poolType7","activity_chrisEve_zhanjian","activity_chrisEve_tezhanzhanjian"}
    local bgIcon = "iconBg_gray.png"

    local widthTb = {0.2,0.5,0.8}
    for i=1,3 do
        local centerX = bgDia:getContentSize().width*widthTb[i]
        local centerY = bgIconPosHeight

        local iconBKg = CCSprite:createWithSpriteFrameName("acChrisEve_new_fr.png")
        iconBKg:setAnchorPoint(ccp(0.5,0.5))
        iconBKg:setPosition(ccp(centerX,centerY))
        bgDia:addChild(iconBKg)

        local labBkg = CCSprite:createWithSpriteFrameName("acChrisEve_new_banner.png")
        labBkg:setAnchorPoint(ccp(0.5,0.5))
        labBkg:setPosition(ccp(centerX,centerY-55))
        bgDia:addChild(labBkg)

        local giftBg = GetButtonItem(bgIcon,bgIcon,bgIcon,touch33,10+i,nil,nil)
        giftBg:setScale(1.0)
        giftBg:setAnchorPoint(ccp(0.5,0.5))
        local giftBg_Menu=CCMenu:createWithItem(giftBg)
        giftBg_Menu:setPosition(ccp(centerX,centerY))
        giftBg_Menu:setTouchPriority(-(self.layerNum-1)*20-4)
        bgDia:addChild(giftBg_Menu) 
        table.insert(self.sendGiftBgTb,giftBg_Menu)
        table.insert(self.sendGiftPosTb,ccp(bgDia:getContentSize().width*widthTb[i],bgIconPosHeight))

        local cloud2 = CCSprite:createWithSpriteFrameName("acChrisEve_icon_bkg_snow.png")
        cloud2:setAnchorPoint(ccp(0.5,0.5))
        cloud2:setScaleX(0.8)
        cloud2:setPosition(ccp(giftBg:getContentSize().width*0.5,giftBg:getContentSize().height-5))
        giftBg:addChild(cloud2,2)

        local plusSp = CCSprite:createWithSpriteFrameName("acChrisEve_new_plus.png")
        plusSp:setAnchorPoint(ccp(0.5,0.5))
        plusSp:setPosition(ccp(giftBg:getContentSize().width*0.5,giftBg:getContentSize().height*0.5))
        giftBg:addChild(plusSp,2)
        table.insert(self.plusTb,plusSp)

        local fadeOut=CCTintTo:create(1,150,150,150)
        local fadeIn=CCTintTo:create(1,255,255,255)
        local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
        plusSp:runAction(CCRepeatForever:create(seq))

        local giftStr = GetTTFLabelWrap(getlocal(showStr[i]),G_getLS(19,16),CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        giftStr:setAnchorPoint(ccp(0.5,1))
        giftStr:setPosition(ccp(bgDia:getContentSize().width*widthTb[i],bgIconPosHeight-giftBg:getContentSize().height*0.5+0.5))
        bgDia:addChild(giftStr)

        local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),onHide)
        touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-5)
        touchDialogBg:setScale(0.78)
        touchDialogBg:setContentSize(CCSizeMake(giftBg:getContentSize().width,giftBg:getContentSize().height))
        touchDialogBg:setOpacity(0)
        touchDialogBg:setAnchorPoint(ccp(0.5,0.5))
        touchDialogBg:setPosition(bgDia:getContentSize().width*widthTb[i],bgIconPosHeight)
        bgDia:addChild(touchDialogBg)
        table.insert(self.sendGiftMaskTb,touchDialogBg)
        --LockIconCheckPoint
        local touchDialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),onHide)
        touchDialogBg2:setTouchPriority(-(self.layerNum-1)*20-5)
        touchDialogBg2:setScale(1)
        touchDialogBg2:setContentSize(CCSizeMake(giftBg:getContentSize().width,giftBg:getContentSize().height))
        touchDialogBg2:setOpacity(199)
        touchDialogBg2:setAnchorPoint(ccp(0.5,0.5))
        touchDialogBg2:setPosition(getCenterPoint(touchDialogBg))
        touchDialogBg:addChild(touchDialogBg2)

        local lockIcon = CCSprite:createWithSpriteFrameName("acChrisEve_new_lock.png")
        lockIcon:setAnchorPoint(ccp(0.5,0.5))
        lockIcon:setScale(1.05)
        lockIcon:setPosition(ccp(bgDia:getContentSize().width*widthTb[i],bgIconPosHeight))
        bgDia:addChild(lockIcon)
        table.insert(self.lockTb,lockIcon)

        if self.sendGiftDataTb  and SizeOfTable(self.sendGiftDataTb) ==0 then
            touchDialogBg:setVisible(false)
            lockIcon:setVisible(false)
            touchDialogBg:setPosition(ccp(bgDia:getContentSize().width*widthTb[i],999999))
            lockIcon:setPosition(ccp(bgDia:getContentSize().width*widthTb[i],999999))
        end

        local acVo = acChrisEveVoApi:getAcVo()
        if base.serverTime > acVo.acEt -86400  then
            touchDialogBg:setVisible(true)
            lockIcon:setVisible(true)
            lockIcon:setPosition(ccp(bgDia:getContentSize().width*widthTb[i],bgIconPosHeight))
            touchDialogBg:setPosition(bgDia:getContentSize().width*widthTb[i],bgIconPosHeight)
        end
    end
    local function touchDialog()
        print("big~~touchDialog~")
    end
    local function touchDialogBg3( )
        
    end
    self.sendGiftUpMaskDialog = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    self.sendGiftUpMaskDialog:setTouchPriority(-(self.layerNum-1)*20-6)
    local rect=CCSizeMake(bgDia:getContentSize().width-4,bgDia:getContentSize().height)
    self.sendGiftUpMaskDialog:setContentSize(rect)
    self.sendGiftUpMaskDialog:setIsSallow(true)
    self.sendGiftUpMaskDialog:setAnchorPoint(ccp(0.5,0))
    self.sendGiftUpMaskDialog:setOpacity(0)
    -- self.touchDialogBg:setPosition(ccp(bgDia:getContentSize().width*0.5,1))
    self.sendGiftUpMaskDialog:setPosition(ccp(bgDia:getContentSize().width*0.5,bgDia:getContentSize().height+9999))
    bgDia:addChild(self.sendGiftUpMaskDialog,1)

    self.sendGiftChooseInDialog = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialogBg3);
    self.sendGiftChooseInDialog:setTouchPriority(-(self.layerNum-1)*20-5)
    local rect=CCSizeMake(640,696)
    self.sendGiftChooseInDialog:setContentSize(rect)
    self.sendGiftChooseInDialog:setAnchorPoint(ccp(0.5,0))
    self.sendGiftChooseInDialog:setOpacity(0)
    -- self.touchDialogBg:setPosition(ccp(bgDia:getContentSize().width*0.5,1))
    self.sendGiftChooseInDialog:setPosition(ccp(bgDia:getContentSize().width*0.5,1-bgDia:getContentSize().height*0.67))
    bgDia:addChild(self.sendGiftChooseInDialog,1)

    -- self.downBg= LuaCCScale9Sprite:createWithSpriteFrameName("acChrisEve_new_bg2.png",CCRect(130, 50, 1, 1),function () do return end end)
    self.downBg= G_addSp(self.sendGiftChooseInDialog, ccp(self.sendGiftChooseInDialog:getContentSize().width*0.5,self.sendGiftChooseInDialog:getContentSize().height), "acChrisEve_new_bg2.png", {anchorCcp=ccp(0.5,1)})
    -- self.downBg:setContentSize(CCSizeMake(640,696))
    -- self.downBg:setAnchorPoint(ccp(0.5,1))
    -- self.downBg:setOpacity(100)
    -- self.downBg:setPosition(ccp(self.sendGiftChooseInDialog:getContentSize().width*0.5,self.sendGiftChooseInDialog:getContentSize().height))
    -- self.sendGiftChooseInDialog:addChild(self.downBg,1)

    self.smallBgTitleStr = GetTTFLabelWrap(getlocal(""),strSize2,CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.smallBgTitleStr:setAnchorPoint(ccp(0.5,0.5))
    self.smallBgTitleStr:setColor(ccc3(255,248,157))
    self.smallBgTitleStr:setPosition(self.downBg:getContentSize().width*0.5,self.downBg:getContentSize().height-93)
    self.downBg:addChild(self.smallBgTitleStr,3)

    local function nilFun()
    end
    local titleBkg = LuaCCScale9Sprite:createWithSpriteFrameName("acChrisEve_name_bkg.png",CCRect(127, 30, 1, 1),nilFun)
    titleBkg:setContentSize(CCSizeMake(math.max(self.smallBgTitleStr:getContentSize().width+100, 254), 61))
    titleBkg:setAnchorPoint(ccp(0.5,0.5))
    titleBkg:setPosition(self.smallBgTitleStr:getPositionX(),self.smallBgTitleStr:getPositionY()-3)
    titleBkg:setOpacity(0)
    self.downBg:addChild(titleBkg,2)
    self.smallBgTitleBkg = titleBkg
----
    local function touchDialog2( )
        print("touchDialog2--------")
    end
    self.sendGiftChooseInDialogMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog2);
    self.sendGiftChooseInDialogMask:setTouchPriority(-(self.layerNum-1)*20-7)
    local rect=CCSizeMake(bgDia:getContentSize().width-4,bgDia:getContentSize().height*0.65-2)
    self.sendGiftChooseInDialogMask:setContentSize(rect)
    self.sendGiftChooseInDialogMask:setIsSallow(true)
    self.sendGiftChooseInDialogMask:setAnchorPoint(ccp(0,0))
    self.sendGiftChooseInDialogMask:setOpacity(0)
    -- self.touchDialogBg:setPosition(ccp(bgDia:getContentSize().width*0.5,1))
    self.sendGiftChooseInDialogMask:setPosition(ccp(0,0))
    self.sendGiftChooseInDialog:addChild(self.sendGiftChooseInDialogMask,99999)
----
    --21 31 41
    self.giftChooseBtn =GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",touch33,21,getlocal("dailyAnswer_tab1_btn"),G_getLS(20,18),21)
    self.giftChooseBtn:setAnchorPoint(ccp(0.5,0.5))
    local giftChooseBtnMenu=CCMenu:createWithItem(self.giftChooseBtn)
    giftChooseBtnMenu:setPosition(ccp(self.downBg:getContentSize().width*0.25,55))
    giftChooseBtnMenu:setTouchPriority(-(self.layerNum-1)*20-13)
    self.downBg:addChild(giftChooseBtnMenu,1)  

    self.returnBtn =GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",touch33,22,getlocal("coverFleetBack"),G_getLS(20,18))
    self.returnBtn:setAnchorPoint(ccp(0.5,0.5))
    local returnBtnMenu=CCMenu:createWithItem(self.returnBtn)
    -- returnBtnMenu:setIsSallow(false)
    returnBtnMenu:setPosition(ccp(self.downBg:getContentSize().width*0.75,55))
    returnBtnMenu:setTouchPriority(-(self.layerNum-1)*20-13)
    self.downBg:addChild(returnBtnMenu,1) 

    self.GiftsBgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),touchDialog)--拉霸动画背景
    self.GiftsBgLayer:setContentSize(rect)
    self.GiftsBgLayer:setAnchorPoint(ccp(0.5,1))
    self.GiftsBgLayer:setOpacity(0)
    self.GiftsBgLayer:setPosition(ccp(self.downBg:getContentSize().width*0.5,self.downBg:getContentSize().height-30))
    self.downBg:addChild(self.GiftsBgLayer,2)
    self.smallBgSpSize=CCSizeMake(self.downBg:getContentSize().width,self.downBg:getContentSize().height*0.68)

--ladder_title_bg.png --标题背景框

    local subH  = 20
    if G_isIphone5() == true or G_isIphoneX() == true then
        subH =40
        strSize4 =20
    end
    self.chooseSM = GetTTFLabelWrap(getlocal("activity_chrisEve_GiftChooseSM"),strSize2,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.chooseSM:setAnchorPoint(ccp(0.5,0.5))
    self.chooseSM:setPosition(ccp(self.downBg:getContentSize().width*0.5,118))
    self.downBg:addChild(self.chooseSM,1)

    local titleTb = {"help2_t1_t3","RankScene_name","RankScene_level"}
    self.friendSp = G_addSp(self.downBg, ccp(G_getW(self.downBg)*0.5,G_getH(self.downBg)-180), "acChrisEve_new_titlebg1.png", {childNum=10,anchorCcp=ccp(0.5,0.5),tag=74751})
    local posXTb = {95,248,435}
    for i=1,3 do
        local friendsTitle = GetTTFLabelWrap(getlocal(titleTb[i]),strSize2,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        friendsTitle:setAnchorPoint(ccp(0.5,0.5))
        friendsTitle:setTag(10+i)
        friendsTitle:setPosition(ccp(posXTb[i],G_getH(self.downBg)-180))
        self.downBg:addChild(friendsTitle,11)
        friendsTitle:setVisible(false)
    end

    self.choosePayStrBg = G_addSp(self.downBg, ccp(self.downBg:getContentSize().width*0.5+10,self.downBg:getContentSize().height-185), "acChrisEve_new_hint.png", {childNum=9,anchorCcp=ccp(0.5,0.5)})
    self.choosePayStrBg:setVisible(false)

    local choosePayStr = GetTTFLabelWrap(getlocal("activity_chrisEve_choosePayStr"),strSize3,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    choosePayStr:setAnchorPoint(ccp(0.5,0.5))
    choosePayStr:setPosition(getCenterPoint(self.choosePayStrBg))
    self.choosePayStrBg:addChild(choosePayStr,10)
    choosePayStr:setColor(G_ColorYellow2)

    self.choosePaygetValueStr = GetTTFLabelWrap(getlocal("activity_chrisEve_choosePayGetValueStr",{0}),strSize4,CCSizeMake(self.downBg:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.choosePaygetValueStr:setAnchorPoint(ccp(0.5,0.5))
    self.choosePaygetValueStr:setPosition(ccp(self.downBg:getContentSize().width*0.5,self.returnBtn:getContentSize().height+self.returnBtn:getPositionY()+70))
    self.downBg:addChild(self.choosePaygetValueStr,10)
    self.choosePaygetValueStr:setVisible(false)

    G_addScale9Sp(self.downBg, ccp(G_getW(self.downBg)/2,155), "acChrisEve_new_s9bg1.png", CCRect(20, 20, 1, 1), CCSizeMake(560, 390), {anchorCcp=ccp(0.5,0), opacity=255} )

    local function callBack2(...)
       return self:eventHandler2(...)
    end
    local hd= LuaEventHandler:createHandler(callBack2)
    self.tv2=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(640 ,330),nil)
    self.GiftsBgLayer:addChild(self.tv2,2)
    self.tv2:setPosition(ccp(0,-10))
    self.tv2:setAnchorPoint(ccp(0,0))
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.GiftsBgLayer:setTouchPriority(-(self.layerNum-1)*20-6)
    self.tv2:setMaxDisToBottomOrTop(100)

    local touchbg1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialogBg3);
    touchbg1:setTouchPriority(-(self.layerNum-1)*20-12)
    local rect=CCSizeMake(640,696)
    touchbg1:setContentSize(rect)
    touchbg1:setAnchorPoint(ccp(0,1))
    touchbg1:setOpacity(0)
    touchbg1:setPosition(ccp(0,-10))
    self.GiftsBgLayer:addChild(touchbg1,1)


    if self.sendGiftDataTb  and SizeOfTable(self.sendGiftDataTb) ==0 then
        self.chooseFriBtn:setEnabled(false)
    end
     
end

function acChrisEveTab1:eventHandler2( handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
       return 1
   elseif fn=="tableCellSizeForIndex" then
        local giftIdx = acChrisEveVoApi:getChooseRewardIdx()
        local singleRewardTb,tbNums = acChrisEveVoApi:getWhiRewardTb(giftIdx)
        local lastNums = nil
        local friendsTb =nil
        if acChrisEveVoApi:getClickTag() ==5 then
            friendsTb =acChrisEveVoApi:getFriendTb()
            tbNums = SizeOfTable(friendsTb)
        end
        
        if acChrisEveVoApi:getClickTag() == 5 then
            if tbNums <= 5 then
                return  CCSizeMake(self.smallBgSpSize.width,self.smallBgSpSize.height)
            else
                lastNums = tbNums-5
                return  CCSizeMake(self.smallBgSpSize.width,self.smallBgSpSize.height+lastNums*75)
            end
        else
            if tbNums <9 then
                return  CCSizeMake(self.smallBgSpSize.width,self.smallBgSpSize.height)
            else
                lastNums = math.ceil((tbNums-8)/4)
                return CCSizeMake(self.smallBgSpSize.width,self.smallBgSpSize.height+lastNums*100+10)
            end
        end
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        local strSize2 = G_getLS(20,18)
        local function touch( )
        end     
        local giftIdx = acChrisEveVoApi:getChooseRewardIdx()
        local singleRewardTb,tbNums,lostGemsTbTop,inMyGiftTimesTb = acChrisEveVoApi:getWhiRewardTb(giftIdx)
        -- local sid =acChrisEveVoApi:getWhiSid(singleRewardTb,giftIdx)
        local friendsTb =nil
        if acChrisEveVoApi:getClickTag() ==5 then
            friendsTb =acChrisEveVoApi:getFriendTb()
            tbNums = SizeOfTable(friendsTb)
        end
        local msTb = {}

        if self.tv2 then
            self.tv2:setPosition(ccp(0,-10))
        end
        if acChrisEveVoApi:getClickTag() == 5 then
            if self.tv2 then
                self.tv2:setPosition(ccp(0,8))
            end
            -- if tbNums <= 5 then
            --     msTb = CCSizeMake(self.smallBgSpSize.width,self.smallBgSpSize.height)
            -- else
            --     lastNums = tbNums-5
            --     msTb = CCSizeMake(self.smallBgSpSize.width,self.smallBgSpSize.height+lastNums*65+10)
            -- end
            if tbNums <9 then
                msTb = CCSizeMake(self.smallBgSpSize.width,self.smallBgSpSize.height)
            else
                lastNums = math.ceil((tbNums-8)/4)
                msTb = CCSizeMake(self.smallBgSpSize.width,self.smallBgSpSize.height+lastNums*75+10)
            end
        else
            if tbNums <9 then
                msTb = CCSizeMake(self.smallBgSpSize.width,self.smallBgSpSize.height)
            else
                lastNums = math.ceil((tbNums-8)/4)
                msTb = CCSizeMake(self.smallBgSpSize.width,self.smallBgSpSize.height+lastNums*100+10)
            end
        end
        local smallBgSp =LuaCCScale9Sprite:createWithSpriteFrameName("acChrisEve_new_s9bg1.png",CCRect(20, 20, 1, 1),touch)--拉霸动画背景
        smallBgSp:setContentSize(CCSizeMake(msTb.width,msTb.height))
        smallBgSp:setOpacity(0)
        smallBgSp:setAnchorPoint(ccp(0.5,0.5))
        smallBgSp:setPosition(ccp(msTb.width*0.5,msTb.height*0.5))
        cell:addChild(smallBgSp,3)
        -- print("here???????idx----->",idx)
        
        local clickTag = acChrisEveVoApi:getClickTag()
        if clickTag <40 or clickTag == 41 then
            -- self.titleBg:setVisible(true)
            self.smallBgTitleStr:setVisible(true)
            self.smallBgTitleBkg:setVisible(true)
        else
            -- self.titleBg:setVisible(false)
            self.smallBgTitleStr:setVisible(false)
            self.smallBgTitleBkg:setVisible(false)
        end

        if clickTag <5 then
            -- print("giftIdx----strSize2",giftIdx,strSize2)   
            local titleTb = {"ac_yrj_lb_poolType7","activity_chrisEve_zhanjian","activity_chrisEve_tezhanzhanjian"}
            self.smallBgTitleStr:setString(getlocal("activity_chrisEve_smallBgTitle_1",{getlocal(titleTb[giftIdx])}))
            self.smallBgTitleBkg:setContentSize(CCSizeMake(math.max(self.smallBgTitleStr:getContentSize().width+100, 254), 61))
            self.GiftsBgLayer:setPosition(ccp(self.downBg:getContentSize().width*0.5,self.downBg:getContentSize().height-30))
            self.GiftsBgLayer:setContentSize(CCSizeMake(self.downBg:getContentSize().width*0.95,self.downBg:getContentSize().height*0.68))
            self.chooseSM:setVisible(true)
            self.choosePayStrBg:setVisible(false)
            self.choosePaygetValueStr:setVisible(false)
            for i=1,3 do
                local showTitle = tolua.cast(self.downBg:getChildByTag(10+i),"CCLabelTTF")
                showTitle:setVisible(false)
                self.friendSp:setVisible(false)
            end
            local posNum = 0
            local reSize = SizeOfTable(singleRewardTb)+1
            for k,v in pairs(singleRewardTb) do
                -- print("kkkk------>",k)
                local function propInfo( )
                    acChrisEveVoApi:setSelectTb(v)
                    if acChrisEveVoApi:getSelectIdx() ==reSize-k then
                        local item = v
                        propInfoDialog:create(sceneGame,item,self.layerNum+1)
                    else
                        acChrisEveVoApi:setSelectIdx(tonumber(reSize-k))
                        for i=1,SizeOfTable(self.awardPicTb) do
                            local awardPic = tolua.cast(self.awardPicTb[i],"CCSprite")
                            local scX = awardPic:getContentSize().width/75
                            if i ==k then
                                G_addRectFlicker(awardPic,scX,scX)
                            else
                                G_removeFlicker(awardPic)
                            end
                        end
                    end
                end 
                
                
                if math.floor(k%4)==1 then
                    posNum =1
                else
                    posNum =posNum+1
                end
                local awardPic = G_getItemIcon(v,100,false,self.layerNum,propInfo)
                awardPic:setTouchPriority(-(self.layerNum-1)*20-8)
                awardPic:setPosition(ccp(-20+ (G_VisibleSizeWidth)/5*posNum,smallBgSp:getContentSize().height*1-60-160*(math.ceil(k/4)-1)))
                smallBgSp:addChild(awardPic,1)
                table.insert(self.awardPicTb,awardPic)

                local iconNum = v.num
                local iconLabel = GetTTFLabel("x"..iconNum,25)
                iconLabel:setAnchorPoint(ccp(1,0))
                iconLabel:setPosition(ccp(awardPic:getContentSize().width-4,4))
                awardPic:addChild(iconLabel,1)
                iconLabel:setScale(awardPic:getContentSize().width*0.2/25)


                local lostGemsTimesTop = lostGemsTbTop[k] --送礼最高此时
                local curLostGemsTimes = inMyGiftTimesTb[k] --当前送礼次数
                if curLostGemsTimes >lostGemsTimesTop then
                    curLostGemsTimes =lostGemsTimesTop
                end
                local sendGiftCurTime = GetTTFLabelWrap(getlocal("super_weapon_challenge_troops_schedule",{curLostGemsTimes,lostGemsTimesTop}),20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                sendGiftCurTime:setAnchorPoint(ccp(0.5,1))
                sendGiftCurTime:setPosition(ccp(-20+ (G_VisibleSizeWidth)/5*posNum,awardPic:getPositionY()-50))
                smallBgSp:addChild(sendGiftCurTime,1)
                if curLostGemsTimes ==lostGemsTimesTop then
                    sendGiftCurTime:setColor(G_ColorRed)
                end

            end
        elseif clickTag ==5 then
            self.smallBgTitleStr:setString(getlocal("mailList"))
            self.GiftsBgLayer:setPosition(ccp(self.downBg:getContentSize().width*0.5,self.downBg:getContentSize().height-70))
            self.GiftsBgLayer:setContentSize(CCSizeMake(self.downBg:getContentSize().width*0.95,self.downBg:getContentSize().height*0.68))
            self.chooseSM:setVisible(false)
            self.choosePayStrBg:setVisible(false)
            self.choosePaygetValueStr:setVisible(false)
            local friendsTb = acChrisEveVoApi:getFriendTb()
            if friendsTb and SizeOfTable(friendsTb)>0 then
                local function touch9( tag,object )
                    local idx =tag -10
                    acChrisEveVoApi:setSureFriend(friendsTb[idx])
                    for k,v in pairs(self.chooseFriendBtnTb) do
                        if k ==idx then
                            self.choosedTbStr[k]:setVisible(true)
                            self.chooseFriendBtnTb[k]:setVisible(false)
                        else
                             self.choosedTbStr[k]:setVisible(false)
                             self.chooseFriendBtnTb[k]:setVisible(true)
                        end
                    end
                end 
                local posW = 30
                local posH1 = 40
                local posH2 = 78
                if self.chooseFriendBtnTb and SizeOfTable(self.chooseFriendBtnTb)>0 then
                    self.chooseFriendBtnTb ={}
                    self.choosedTbStr ={}
                end

                local tbNums = SizeOfTable(friendsTb)
                local bgH
                if tbNums <= 5 then
                    bgH = self.smallBgSpSize.height
                else
                    local lastNums = tbNums-5
                    bgH = self.smallBgSpSize.height+lastNums*75
                end
                smallBgSp:setAnchorPoint(ccp(0.5,1))
                smallBgSp:setPosition(ccp(msTb.width*0.5,bgH))

                for k,v in pairs(friendsTb) do
                    -- local cellPosY = smallBgSp:getContentSize().height-posH1-(k-1)*posH2-10
                    local cellPosY = smallBgSp:getContentSize().height-(k-0.5)*posH2
                    G_addSp(smallBgSp, ccp(35,cellPosY), "acChrisEve_new_cellBg.png", {anchorCcp=ccp(0,0.5)})

                    local jx = playerVoApi:getRankIconName(tonumber(v.rank))
                    local jxIcon = CCSprite:createWithSpriteFrameName(jx)-------
                    jxIcon:setAnchorPoint(ccp(0.5,0.5))
                    jxIcon:setPosition(ccp(80,cellPosY))
                    smallBgSp:addChild(jxIcon,1)

                    local friendName = GetTTFLabelWrap(v.nickname,G_getLS(20,16),CCSizeMake(170,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    friendName:setAnchorPoint(ccp(0.5,0.5))
                    friendName:setPosition(ccp(230,cellPosY))
                    friendName:setColor(G_ColorYellowPro)
                    smallBgSp:addChild(friendName,1)

                    local levelStr = GetTTFLabelWrap(getlocal("fightLevel",{v.level}),strSize2,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    levelStr:setAnchorPoint(ccp(0.5,0.5))
                    levelStr:setPosition(ccp(420,cellPosY))
                    levelStr:setColor(G_ColorYellow2)
                    smallBgSp:addChild(levelStr,1)

                    local chooseFriendBtn = GetButtonItem("acChrisEve_new_check1.png","acChrisEve_new_check1.png","acChrisEve_new_check1.png",touch9,k+10,"",25,k+10)
                    chooseFriendBtn:setAnchorPoint(ccp(0.5,0.5))
                    chooseFriendBtn:setScale(1)
                    table.insert(self.chooseFriendBtnTb,chooseFriendBtn)
                    local chooseFriendBtnMenu=CCMenu:createWithItem(chooseFriendBtn)
                    chooseFriendBtnMenu:setPosition(ccp(515,cellPosY))
                    chooseFriendBtnMenu:setTouchPriority(-(self.layerNum-1)*20-7)
                    smallBgSp:addChild(chooseFriendBtnMenu,1) 
                    
                    local chooseFriendBtn = GetButtonItem("acChrisEve_new_check0.png","acChrisEve_new_check0.png","acChrisEve_new_check0.png",function ()end,k+10,"",25,k+10)
                    chooseFriendBtn:setAnchorPoint(ccp(0.5,0.5))
                    chooseFriendBtn:setScale(1)
                    table.insert(self.choosedTbStr,chooseFriendBtn)
                    chooseFriendBtn:setVisible(false)
                    local chooseFriendBtnMenu=CCMenu:createWithItem(chooseFriendBtn)
                    chooseFriendBtnMenu:setPosition(ccp(515,cellPosY))
                    chooseFriendBtnMenu:setTouchPriority(-(self.layerNum-1)*20-0)
                    smallBgSp:addChild(chooseFriendBtnMenu,1) 

                    -- local choosed = GetTTFLabelWrap(getlocal("choosed"),strSize2,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    -- choosed:setAnchorPoint(ccp(0.5,0.5))
                    -- -- choosed:setTag()
                    -- choosed:setColor(G_ColorGreen)
                    -- choosed:setVisible(false)
                    -- choosed:setPosition(ccp(-posW+ (G_VisibleSizeWidth -40)/5*4,cellPosY))
                    -- smallBgSp:addChild(choosed,1)
                    -- table.insert(self.choosedTbStr,choosed)

                end
            end
        elseif clickTag ==41 then
            self.smallBgTitleStr:setString(getlocal("acChrisEveNew_lb1"))
            smallBgSp:setContentSize(CCSizeMake(smallBgSp:getContentSize().width,smallBgSp:getContentSize().height*0.9))
            smallBgSp:setPosition(ccp(smallBgSp:getPositionX(),smallBgSp:getPositionY()+10))
            self.chooseSM:setVisible(false)
            self.choosePayStrBg:setVisible(true)
            self.choosePaygetValueStr:setVisible(true)
            for i=1,3 do
                local showTitle = tolua.cast(self.downBg:getChildByTag(10+i),"CCLabelTTF")
                showTitle:setVisible(false)
                self.friendSp:setVisible(false)
            end
            local chooseIdx = acChrisEveVoApi:getChooseRewardIdx()
            local selectIdx = acChrisEveVoApi:getSelectIdx()
            -- print("selectIdx------>",selectIdx)

            acChrisEveVoApi:setWhiPayTb(chooseIdx,selectIdx)
            local payTb = acChrisEveVoApi:getWhiPayTb( )
            local itemPosXTb = {175,405}

            -- print("payTb.index---->",payTb.index)
            local function checkUpCallBack(tag,object)
                if tag ==101 then
                     self.checkDownBtn:setPosition(ccp(itemPosXTb[tag-100],smallBgSp:getContentSize().height-170))
                     self.checkDownBtn:setVisible(true)
                     acChrisEveVoApi:setChoosePayType(0)
                     self.payTotalStr:setString(payTb.p)   
                     if playerVoApi:getGems() <payTb.p  then
                        self.lastNumsStrddd:setColor(G_ColorRed)
                        self.payTotalStr:setColor(G_ColorRed)
                     else
                        self.lastNumsStrddd:setColor(G_ColorWhite)
                        self.payTotalStr:setColor(G_ColorWhite)
                     end                 --
                elseif tag ==102 then
                     self.checkDownBtn:setPosition(ccp(itemPosXTb[tag-100],smallBgSp:getContentSize().height-170))
                     self.checkDownBtn:setVisible(true)
                     acChrisEveVoApi:setChoosePayType(1)
                     self.payTotalStr:setString(payTb.p +payTb.g)

                     if playerVoApi:getGems() <payTb.p  then
                        self.lastNumsStrddd:setColor(G_ColorRed)
                     else
                        self.lastNumsStrddd:setColor(G_ColorWhite)
                     end
                     if playerVoApi:getGems() <payTb.p+payTb.g then
                        self.payTotalStr:setColor(G_ColorRed)
                     else
                        self.payTotalStr:setColor(G_ColorWhite)
                     end 
                 end

            end 
---------
            local payNeedData = nil
            local nowHas = nil
            local needCostKey = nil
            local giftData = acChrisEveVoApi:getWhiPayTb( )
            -- print("giftData.index--->",giftData.index)
            local tuid = acChrisEveVoApi:getTuid()
            local allGemsGost = giftData.p+giftData.g
---------   
            self.choosePaygetValueStr:setString(getlocal("activity_chrisEve_choosePayGetValueStr",{giftData.d}))
            for i=1,2 do
                local choosePayStr = GetTTFLabelWrap(getlocal("activity_chrisEve_choosePay_"..i),strSize2,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                choosePayStr:setAnchorPoint(ccp(0.5,0.5))
                choosePayStr:setPosition(ccp(itemPosXTb[i],smallBgSp:getContentSize().height+2))
                smallBgSp:addChild(choosePayStr,1)



                local payPic = nil
                local payNums = nil
                local lastNums = nil
                if i ==1 then
                    --G_dayin(payTb["n"])
                    local formatPayTb = FormatItem(payTb["n"],false)
                    --G_dayin(formatPayTb[1])
                    payPic = G_getItemIcon(formatPayTb[1],100,true,self.layerNum)
                    payNums =formatPayTb[1].num
                    payPic:setTouchPriority(-(self.layerNum-1)*20-8)
                else
                    payPic =GetBgIcon("GoldImage.png",nil,"Icon_BG.png",80,100)
                    payNums =payTb.g
                end
                
                payPic:setAnchorPoint(ccp(0.5,1))
                payPic:setPosition(ccp(itemPosXTb[i],choosePayStr:getPositionY()-15))
                smallBgSp:addChild(payPic,1)

                local payNum = GetTTFLabelWrap(getlocal("willLostNums",{payNums}),strSize2,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                payNum:setAnchorPoint(ccp(0.5,0.5))
                payNum:setPosition(ccp(itemPosXTb[i],choosePayStr:getPositionY()-130))
                smallBgSp:addChild(payNum,1)

                local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
                goldIcon:setScale(0.8)
                smallBgSp:addChild(goldIcon,1)

                
                local checkUpBtn = GetButtonItem("acChrisEve_new_check1.png","acChrisEve_new_check1.png","acChrisEve_new_check1.png",checkUpCallBack,100+i,nil)
                checkUpBtn:setAnchorPoint(ccp(0.5,0.5))
                local checkUpBtnMenu=CCMenu:createWithItem(checkUpBtn)
                checkUpBtnMenu:setTouchPriority(-(self.layerNum-1)*20-8)
                checkUpBtnMenu:setPosition(ccp(itemPosXTb[i],choosePayStr:getPositionY()-170))
                smallBgSp:addChild(checkUpBtnMenu)

                
                local lineSp=CCSprite:createWithSpriteFrameName("acChrisEve_new_line1.png")
                lineSp:setAnchorPoint(ccp(0.5,0.5))
                lineSp:setScale(0.9)
                lineSp:setPosition(ccp(smallBgSp:getContentSize().width*0.5,choosePayStr:getPositionY()-205))
                smallBgSp:addChild(lineSp,1)

                

                local feePosY = choosePayStr:getPositionY()-235
                if i ==1 then
                    -- 选中状态
                    self.checkDownBtn=CCSprite:createWithSpriteFrameName("acChrisEve_new_check0.png")
                    self.checkDownBtn:setAnchorPoint(ccp(0.5,0.5))
                    self.checkDownBtn:setPosition(ccp(itemPosXTb[i],choosePayStr:getPositionY()-170))
                    smallBgSp:addChild(self.checkDownBtn,1)
                    self.checkDownBtn:setVisible(false)

                    local feePosX = smallBgSp:getContentSize().width-80
                    lastNums =payTb.p
                    local XmasOldManPayStr = GetTTFLabelWrap(getlocal("activity_chrisEve_XmasOldMan"),strSize2,CCSizeMake(250,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
                    XmasOldManPayStr:setAnchorPoint(ccp(1,0.5))
                    XmasOldManPayStr:setPosition(ccp(feePosX-110,feePosY))
                    smallBgSp:addChild(XmasOldManPayStr,1)

                    goldIcon:setPosition(ccp(feePosX,feePosY))
                    goldIcon:setAnchorPoint(ccp(1,0.5))

                    self.lastNumsStrddd = GetTTFLabel(lastNums,strSize2)
                    self.lastNumsStrddd:setAnchorPoint(ccp(1,0.5))
                    self.lastNumsStrddd:setPosition(ccp(feePosX-goldIcon:getContentSize().width-5,feePosY))
                    smallBgSp:addChild(self.lastNumsStrddd,1)
                    --lastNumsStr


                    local deData = giftData["n"]
                    for k,v in pairs(deData) do
                        for i,j in pairs(v) do
                            needCostKey =i
                            payNeedData =j
                        end
                        local costId = tonumber(RemoveFirstChar(needCostKey))
                        -- print("k--->",k,needCostKey,payNeedData,costId)
                        if k =="e" then
                            nowHas = accessoryVoApi:getShopPropNum()[needCostKey]
                             acChrisEveVoApi:setCostType(k)
                        elseif k =="o" then
                            nowHas = tankVoApi:getTankCountByItemId(costId)
                        elseif k =="p" then
                            nowHas = bagVoApi:getItemNumId(costId)
                        -- elseif k =="h" then
                        end
                        
                    end
                    -- print("nowHas--1111--payNeedData--->",nowHas,payNeedData)
                    if nowHas and nowHas<payNeedData then
                        payNum:setColor(G_ColorRed)
                    end

                    local function onHide( )
                    end 
                    local touchDialogBg3 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),onHide)
                    touchDialogBg3:setTouchPriority(-(self.layerNum-1)*20-2)
                    -- touchDialogBg3:setScale(0.8)
                    touchDialogBg3:setContentSize(CCSizeMake(lineSp:getContentSize().width-4,66+goldIcon:getContentSize().height*0.5))
                    touchDialogBg3:setOpacity(0)
                    touchDialogBg3:setAnchorPoint(ccp(0.5,1))
                    smallBgSp:addChild(touchDialogBg3)
                    touchDialogBg3:setPosition(ccp(smallBgSp:getContentSize().width*0.5,lineSp:getPositionY()))
                else
                    feePosY = feePosY - 30
                    local feePosX = smallBgSp:getContentSize().width-80
                    -- lastNums =payTb.p +payTb.g
                    local allPayStr = GetTTFLabel(getlocal("activity_chrisEve_payTotal"),strSize2)
                    allPayStr:setAnchorPoint(ccp(1,0.5))
                    allPayStr:setPosition(ccp(feePosX-110,feePosY))
                    smallBgSp:addChild(allPayStr,1)

                    goldIcon:setPosition(ccp(feePosX,feePosY))
                    goldIcon:setAnchorPoint(ccp(1,0.5))
--activity_chrisEve_payTotal
                    self.payTotalStr = GetTTFLabel(payTb.p,strSize2)
                    self.payTotalStr:setAnchorPoint(ccp(1,0.5))
                    self.payTotalStr:setPosition(ccp(feePosX-goldIcon:getContentSize().width-5,feePosY))
                    smallBgSp:addChild(self.payTotalStr,1)

                    if playerVoApi:getGems() < allGemsGost then
                        payNum:setColor(G_ColorRed)
                    end
                end
                    
            end
        end
        -- self:initWholeSp(self.wholeBgSp)
       cell:autorelease()
       return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

function acChrisEveTab1:sendGiftChooseInDialogAction(btnIdx,bgDia)
    -- print("btnIdx----->",btnIdx)
    if btnIdx >10 and btnIdx<15 then
        self.chooseGift:setColor(self.lColor1)
        self.chooseFriend:setColor(self.lColor2)
        self.choosePay:setColor(self.lColor2)
        self.surePay:setColor(self.lColor2)

        self.rightPoint1:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab0.png"))
        self.rightPoint2:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
        self.rightPoint3:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
        self.rightPoint4:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
    elseif btnIdx==25 or btnIdx ==32 then
        self.chooseGift:setColor(self.lColor2)
        self.chooseFriend:setColor(self.lColor1)
        self.choosePay:setColor(self.lColor2)
        self.surePay:setColor(self.lColor2)

        self.rightPoint1:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
        self.rightPoint2:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab0.png"))
        self.rightPoint3:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
        self.rightPoint4:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
    elseif btnIdx==31 then
        self.chooseGift:setColor(self.lColor2)
        self.chooseFriend:setColor(self.lColor2)
        self.choosePay:setColor(self.lColor1)
        self.surePay:setColor(self.lColor2)

        self.rightPoint1:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
        self.rightPoint2:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
        self.rightPoint3:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab0.png"))
        self.rightPoint4:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acChrisEve_new_tab1.png"))
    elseif btnIdx ==41 then
        print("btnIdx~~~ 41??")

    end
    self.sendGiftUpMaskDialog:setPosition(ccp(bgDia:getContentSize().width*0.5,3))
    if btnIdx>14 then
        self.sendGiftChooseInDialogMask:setPosition(ccp(0,0))--小板子遮罩
    end

    local function onFlipHandlerToShowppp( )
        self.sendGiftChooseInDialogMask:setPosition(ccp(0,99999))
    end
    local moveby=CCMoveTo:create(0.5,ccp(bgDia:getContentSize().width*0.5,1))
    local callFunc=CCCallFunc:create(onFlipHandlerToShowppp)
    local acArr=CCArray:create()
    acArr:addObject(moveby)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    self.sendGiftChooseInDialog:runAction(seq)
end

function acChrisEveTab1:tick( )
    if acChrisEveVoApi:getIsNewData() ==1 then
        acChrisEveVoApi:setIsNewData(0)
        self:getNewData()
    elseif acChrisEveVoApi:getIsNewData() ==3 then
        acChrisEveVoApi:setIsNewData(0)
        local recList = acChrisEveVoApi:getRecGiftTb()
        local recIdx = 0
        if acChrisEveVoApi:getFirstRecTime() ==0  then
            recIdx =1
        end
        if recList and SizeOfTable(recList)>0 then
            recIdx =recIdx+SizeOfTable(recList)
        end
        if recIdx ==0 then
            self.rewardCenterBtnBg:setVisible(false)
            -- self.xPic:setVisible(false)
            self.giftBoxIdx:setVisible(false)
        end
        self.giftBoxIdx:setString("*"..recIdx)
    end

    local istoday = acChrisEveVoApi:isToday()
    -- print("istoday ~= self.isToday----",istoday,self.isToday)
    if istoday ==false then
        acChrisEveVoApi:setSendAllTimes(0)
        local topTimes = acChrisEveVoApi:getTopSendTime( )
        local curSendTimes = acChrisEveVoApi:getSendAllTimes()
        self.sendTimes:setString(getlocal("activity_chrisEve_sendTimes",{curSendTimes,topTimes}))
    end

    local acVo = acChrisEveVoApi:getAcVo()
    if base.serverTime > acVo.acEt -86400 then
        self.rewardCenterBtnBg:setVisible(false)
        -- self.xPic:setVisible(false)
        self.giftBoxIdx:setVisible(false)
        for i=1,3 do
            self.sendGiftMaskTb[i]:setVisible(false)
            self.lockTb[i]:setVisible(true)
            self.plusTb[i]:setVisible(false)
            self.sendGiftMaskTb[i]:setPosition(ccp(self.sendGiftPosTb[i].x,self.sendGiftPosTb[i].y))
            self.lockTb[i]:setPosition(ccp(self.sendGiftPosTb[i].x,self.sendGiftPosTb[i].y))
        end
        acChrisEveVoApi:setSelectTb()
        acChrisEveVoApi:setSelectIdx()
        if self.selectSp ~=nil then
            self.selectSp:setVisible(false)
            self.selectSp:removeFromParentAndCleanup(true)
            self.selectSp=nil
        end
        self.sendGiftChooseInDialog:setPosition(ccp(self.wholeBgSp:getContentSize().width*0.5,1-self.wholeBgSp:getContentSize().height*0.67))
        self.chooseFriBtn:setEnabled(false)
    end
    self:playYanHuaEffect()
end

function acChrisEveTab1:playYanHuaEffect()
    local showT = math.floor(math.random()*11)
    print(showT)
    if showT==2 then
        local particleS = CCParticleSystemQuad:create("public/fireworks.plist")
        particleS.positionType=kCCPositionTypeFree
        particleS:setPosition(ccp(100,G_VisibleSizeHeight-280))
        self.wholeBgSp2:addChild(particleS,2)
        print(1)
    elseif showT==4 then
        local particleS = CCParticleSystemQuad:create("public/fireworks.plist")
        particleS.positionType=kCCPositionTypeFree
        particleS:setPosition(ccp(320,G_VisibleSizeHeight-280))
        self.wholeBgSp2:addChild(particleS,2)
        print(2)
    elseif showT==6 then
        local particleS = CCParticleSystemQuad:create("public/fireworks.plist")
        particleS.positionType=kCCPositionTypeFree
        particleS:setPosition(ccp(350,G_VisibleSizeHeight-500))
        self.wholeBgSp2:addChild(particleS,2)
        print(3)
    elseif showT==8 then
        local particleS = CCParticleSystemQuad:create("public/fireworks.plist")
        particleS.positionType=kCCPositionTypeFree
        particleS:setPosition(ccp(500,G_VisibleSizeHeight-550))
        self.wholeBgSp2:addChild(particleS,2)
        print(4)
    elseif showT==10 then
        local particleS = CCParticleSystemQuad:create("public/fireworks.plist")
        particleS.positionType=kCCPositionTypeFree
        particleS:setPosition(ccp(550,G_VisibleSizeHeight-300))
        self.wholeBgSp2:addChild(particleS,2)
        print(5)
    end
end

function acChrisEveTab1:getNewData( )
    local function sendRequestCallBack(fn,data)
          local ret,sData=base:checkServerData(data)
          if ret ==true then
            if sData.data and sData.data and sData.data.list then
                acChrisEveVoApi:setRecGiftTb(sData.data.list)
            else
                acChrisEveVoApi:setRecGiftTb()
            end
                local recList = acChrisEveVoApi:getRecGiftTb()
                local recIdx = 0
                if acChrisEveVoApi:getFirstRecTime() ==0  then
                    recIdx =1
                end
                if recList and SizeOfTable(recList)>0 then
                    recIdx =recIdx+SizeOfTable(recList)
                end
                if recIdx ==0 then
                    self.rewardCenterBtnBg:setVisible(false)
                    -- self.xPic:setVisible(false)
                    self.giftBoxIdx:setVisible(false)
                else
                    self.rewardCenterBtnBg:setVisible(true)
                    -- self.xPic:setVisible(true)
                    self.giftBoxIdx:setVisible(true)
                end
                -- print("recIdx------>",recIdx)
                self.giftBoxIdx:setString("*"..recIdx)
              -- self.layerTab1:setVisible(true)
                if self.sd ~=nil and self.sd.isRefresh ==false then--有问题
                    self.sd.isRefresh =true
                end
          end
      end
      socketHelper:chrisEveSend(sendRequestCallBack,"get")
end

-- function acChrisEveTab1:actionEye()
--     if self.wholeBgSp then
--         local eyeFrame=CCSprite:createWithSpriteFrameName("eye_2.png")
--         -- local scaleyeH = (self.viewH)/self.wholeBgSp:getContentSize().height
--         -- local scaleyeW = (G_VisibleSizeWidth)/self.wholeBgSp:getContentSize().width
--         eyeFrame:setPosition(self.bgScaleW*207,self.bgScaleH*368)
--         -- eyeFrame:setOpacity(0)
--         self.wholeBgSp:addChild(eyeFrame)

--         local function eyeFunc1( )
--             -- print("eye-----1")
--             eyeFrame:setVisible(true)
--         end
--         local function eyeFunc2( )
--             eyeFrame:setVisible(false)
--         end 
--         local callFunc1=CCCallFunc:create(eyeFunc1)
--         local eyeStr1="eye_2.png"
--         local eyeFrame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(eyeStr1)
--         local eyestr2="eye_1.png"
--         local eyeFrame2=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(eyestr2)
--         local eyeStr3="eye_2.png"
--         local eyeFrame3 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(eyeStr3)
--         local callFunc2=CCCallFunc:create(eyeFunc2)

--         local eyeTb = {eyeFrame1,eyeFrame2,eyeFrame3}
--         local eyeArr=CCArray:create()
--         for i=1,3 do
--             eyeArr:addObject(eyeTb[i])
--         end
--         local animation=CCAnimation:createWithSpriteFrames(eyeArr)
--         animation:setDelayPerUnit(0.05)
--         local animate=CCAnimate:create(animation)
--         local delay=CCDelayTime:create(2)
--         local actionArr = CCArray:create()
--         actionArr:addObject(callFunc1)
--         actionArr:addObject(animate)
--         actionArr:addObject(callFunc2)
--         actionArr:addObject(delay)

--         local seq=CCSequence:create(actionArr)
--         local repeatForever=CCRepeatForever:create(seq)
--         eyeFrame:runAction(repeatForever)
--     end
-- end

function acChrisEveTab1:openInfo( )
    -- print("in openInfo~~~~~")
    local td=smallDialog:new()
    local tabStr = nil 
    tabStr ={"\n",getlocal("activity_chrisEve_d1_tip7"),"\n",getlocal("activity_chrisEve_d1_tip6",{acChrisEveVoApi:getConditiongems()}),"\n",getlocal("activity_chrisEve_d1_tip5"),"\n",getlocal("activity_chrisEve_d1_tip4"),"\n",getlocal("activity_chrisEve_d1_tip3"),"\n",getlocal("activity_chrisEve_d1_tip2"),"\n",getlocal("activity_chrisEve_d1_tip1"),"\n"}
    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,22,{nil,G_ColorYellowPro,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil})
    sceneGame:addChild(dialog,self.layerNum+1)
end