acAnniversary2Tab1=commonDialog:new()

function acAnniversary2Tab1:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self
    self.award={}

    self.cd = 30
    self.count = self.cd

    self.pageBtn={}
    self.pageBtnCur={}
    self.pageBtnNoGet={}

    self.actionSign={1,1,1,1,1}-- 1未播放动画 0已播放
    self.circle1={}
    self.circle2={}
    self.circle3={}
    self.line1={}
    self.line2={}
    self.lb1={}
    self.lb2={}
    self.lb3={}

    self.maxPage = 5
    self.pageHeight = G_VisibleSizeHeight-230
    self.cellHeght = self.pageHeight*self.maxPage

	return nc
end	

function acAnniversary2Tab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initView()
    return self.bgLayer
end

function acAnniversary2Tab1:initView()
    -- local acVo=acJjhdVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX()==true then
        yPosOffset=1136-960
    end

    local function touchDialog()
        if(next(self.award)~=nil)then
            -- PlayEffect(audioCfg.mouseClick)
            -- print("跳过动画")
            -- self.shipBg:stopAllActions()
            -- self.bgLayer:stopAllActions()
            -- local function btnEnableDelay()
            --     self.multiCostBtn:setEnabled(true)
            --     self.oneCostBtn:setEnabled(true)
            -- end
            -- local delay=CCDelayTime:create(1.5)
            -- local callFunc2=CCCallFuncN:create(btnEnableDelay)
            -- local acArr=CCArray:create()
            -- acArr:addObject(delay)
            -- acArr:addObject(callFunc2)
            -- local seq=CCSequence:create(acArr)
            -- self.bgLayer:runAction(seq)
            
            -- G_showRewardTip(self.award,true)
            -- self:updateUI()
            -- self:initShips()
            -- self.award={}
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setIsSallow(false) -- 点击事件透下去
    touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(touchDialogBg,10)

    if(playerVoApi:getPlayerLevel()>=10)then
        local function callBack(...)
            return self:eventHandler(...)
        end
        
        local hd= LuaEventHandler:createHandler(callBack)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,self.pageHeight),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        self.tv:setAnchorPoint(ccp(0,0))
        self.tv:setPosition(ccp(30,25))
        self.tv:setMaxDisToBottomOrTop(120)
        self.bgLayer:addChild(self.tv)

        local function clickPageHandler(object,name,tag)  
            local recordPoint = self.tv:getRecordPoint()

            local idx = tag-1000
            local recordPointY = idx*self.pageHeight

            recordPoint.y = -self.cellHeght+recordPointY
            self.tv:recoverToRecordPoint(recordPoint)

            self:refreshPageBtn()
        end
        for i=1,self.maxPage do
            local pageBtn=LuaCCSprite:createWithSpriteFrameName("acAnni_point1.png",clickPageHandler)
            pageBtn:setTouchPriority(-(self.layerNum-1)*20-2)
            pageBtn:setPosition(80,G_VisibleSizeHeight-350-60*i-yPosOffset/2)
            self.bgLayer:addChild(pageBtn)
            -- pageBtn:setScale(0.5)
            pageBtn:setTag(i+1000)
            self.pageBtn[i]=pageBtn

            local pageBtnNoGet=CCSprite:createWithSpriteFrameName("acAnni_point2.png")
            pageBtnNoGet:setPosition(80,G_VisibleSizeHeight-350-60*i-yPosOffset/2)
            self.bgLayer:addChild(pageBtnNoGet)
            pageBtnNoGet:setVisible(false)
            self.pageBtnNoGet[i] = pageBtnNoGet

            local pageBtnCur=CCSprite:createWithSpriteFrameName("acAnni_point3.png")
            pageBtnCur:setPosition(80,G_VisibleSizeHeight-350-60*i-yPosOffset/2)
            self.bgLayer:addChild(pageBtnCur)
            pageBtnCur:setVisible(false)
            self.pageBtnCur[i] = pageBtnCur
        end

        local arrow=CCSprite:createWithSpriteFrameName("acAnni_arrow.png")
        arrow:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-886-yPosOffset)
        self.bgLayer:addChild(arrow)

        self:refreshPageBtn()
        
        local function delayPlay()
            self:playAction(1)
            self.actionSign[1]=0
        end
        local delay=CCDelayTime:create(0.2)
        local callFunc2=CCCallFuncN:create(delayPlay)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(callFunc2)
        local seq=CCSequence:create(acArr)
        self.bgLayer:runAction(seq)
    else
        local titleLb=GetTTFLabel(getlocal("ac_anniversary2_level"),30)
        titleLb:setAnchorPoint(ccp(0.5,0.5))
        titleLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-495-yPosOffset/2))
        self.bgLayer:addChild(titleLb)
        titleLb:setColor(ccc3(255,255,255))

        local function taskBtnCallback(tag,object)
            PlayEffect(audioCfg.mouseClick)
            activityAndNoteDialog:closeAllDialog()
            newGuidMgr:toNextAfterDone()
            if littleHelperGuide and littleHelperGuide.isGuiding==true then
                littleHelperGuide:setHide()
            end

            G_goToDialog("rr",4,true)
            if guidMgrForTip.isShow == true then
              guidMgrForTip:clear()
            end
        end
        local taskBtn=GetButtonItem("acAnni_newBtn1.png","acAnni_newBtn2.png","acAnni_newBtn2.png",taskBtnCallback,6,getlocal("ac_anniversary2_Up"),24,7,9)
        taskBtn:setAnchorPoint(ccp(0.5,0.5))
        local taskMenu=CCMenu:createWithItem(taskBtn)
        taskMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        taskMenu:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-595-yPosOffset/2))
        self.bgLayer:addChild(taskMenu)
    end

    local function feedClkHandler(tag,object)
        local function sendFeedCallback()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.anniversary2 then
                    local acVo=acAnniversary2VoApi:getAcVo() 
                    acVo:updateSpecialData(sData.data.anniversary2)
                    self:updateUI()

                    local rewardTb=sData.data.anniversary2.reward
                    local rdTb={}
                    for k,v in pairs(rewardTb) do
                        local rd=FormatItem(v)[1]
                        table.insert(rdTb,rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id,tonumber(rd.num),nil,true)
                    end
                    G_showRewardTip(rdTb,true)
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shareSuccess"),30)
            end
            if self.isFeed==0 then
                socketHelper:anniversary2_fbreward(realSwitchSubTab)
            end            
        end
        
        local function feedFun(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                self.isFeed=sData.data.fb or 0
                local url=sData.data.url
                
                local function goFeed()
                    if  FBSdkHelper~=nil and url then
                        local title=platFormCfg.feedTitle
                        if type(title)==type(table) then
                             title=title[G_getCurChoseLanguage()]
                        end
                        local content=""
                        local gameUrl=url
                        local picUrl=serverCfg.feedPicUrl.."feed1.png?tt="..math.random(1,10000)
                        FBSdkHelper:postFeed(title,content,G_getIsMustHttps(gameUrl),G_getIsMustHttps(picUrl),sendFeedCallback)
                    end
                end
                if self.isFeed==1 then
                    goFeed()
                else
                    local vo=acAnniversary2VoApi:getAcVo()
                    local awardStr=""
                    local atb=FormatItem(vo.fbreward,true,true)
                    for k,v in pairs(atb) do
                        awardStr=awardStr..v.name.." x"..v.num.."  "
                    end
                    local feedStr=getlocal("ac_beerfestival_lab15",{awardStr})
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),goFeed,getlocal("dialog_title_prompt"),feedStr,nil,self.layerNum+1,nil,nil,nil,getlocal("activity_heartOfIron_goto"),getlocal("cancel"))
                end
            end
        end
        socketHelper:anniversary2_fbURL(feedFun)
    end
    local feedBtn=GetButtonItem("acAnniversary_fbBtn.png","acAnniversary_fbBtn.png","acAnniversary_fbBtn.png",feedClkHandler)
    feedBtn:setAnchorPoint(ccp(0,0))
    local feedMenu=CCMenu:createWithItem(feedBtn)
    feedMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    feedMenu:setPosition(ccp(50, 50))

    if G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" then
        self.bgLayer:addChild(feedMenu)
    end
end

function acAnniversary2Tab1:getCurPageIdx()
    local y = self.tv:getRecordPoint().y+self.cellHeght-self.pageHeight
    for i=self.maxPage,1,-1 do
        -- print(y,i,(i*self.pageHeight-self.pageHeight*0.5))
        if(y>(i*self.pageHeight-self.pageHeight*0.5))then
            return i+1
        end
    end
    return 1
end

function acAnniversary2Tab1:refreshPageBtn()
    if(playerVoApi:getPlayerLevel()<10)then
        return
    end
    local acVo=acAnniversary2VoApi:getAcVo() 
    for i=1,self.maxPage do
        for i=1,self.maxPage do
            if(acVo.cr[i]==0)then
                self.pageBtn[i]:setVisible(true)
                self.pageBtnNoGet[i]:setVisible(false)
            else
                self.pageBtn[i]:setVisible(false)
                self.pageBtnNoGet[i]:setVisible(true)
            end
        end
        self.pageBtnCur[i]:setVisible(false)
    end
    self.pageBtnCur[self:getCurPageIdx()]:setVisible(true)
    self.pageBtnNoGet[self:getCurPageIdx()]:setVisible(false)
    self.pageBtn[self:getCurPageIdx()]:setVisible(false)

    if(self:getCurPageIdx()~=1)then
        self:playAction(self:getCurPageIdx())
    end
end

function acAnniversary2Tab1:fastTick()
    self.count = self.count - 1
    if(self.count < 0)then
        self.count = self.cd

        self:refreshPageBtn()
    end
end

function acAnniversary2Tab1:playAction(idx)
    if(self.actionSign[idx]==0)then
        return 
    end
    self.actionSign[idx]=0

    -- for i=1,self.maxPage do
    --     self.circle1[i]:stopAllActions()
    --     self.circle2[i]:stopAllActions()
    --     self.circle3[i]:stopAllActions()
    -- end
    local delayTime=0.1
    for i=1,3 do
        self.circle1[idx]:setScale(0.01)
        local delay = CCDelayTime:create(delayTime)
        local scale = CCScaleTo:create(0.5,1)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(scale)
        local seq=CCSequence:create(acArr)
        self.circle1[idx]:runAction(seq)

        self.lb1[idx]:setScale(0.01)
        local delay = CCDelayTime:create(delayTime)
        local scale = CCScaleTo:create(0.5,1)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(scale)
        local seq=CCSequence:create(acArr)
        self.lb1[idx]:runAction(seq)

        self.line1[idx]:setScale(0.01)
        local delay = CCDelayTime:create(delayTime*2)
        local scale = CCScaleTo:create(0.5,self.lineWidth1,1)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(scale)
        local seq=CCSequence:create(acArr)
        self.line1[idx]:runAction(seq)

        self.circle2[idx]:setScale(0.01)
        local delay = CCDelayTime:create(delayTime*3)
        local scale = CCScaleTo:create(0.5,1)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(scale)
        local seq=CCSequence:create(acArr)
        self.circle2[idx]:runAction(seq)

        self.lb2[idx]:setScale(0.01)
        local delay = CCDelayTime:create(delayTime*3)
        local scale = CCScaleTo:create(0.5,1)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(scale)
        local seq=CCSequence:create(acArr)
        self.lb2[idx]:runAction(seq)

        self.line2[idx]:setScale(0.01)
        local delay = CCDelayTime:create(delayTime*4)
        local scale = CCScaleTo:create(0.5,self.lineWidth1,1)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(scale)
        local seq=CCSequence:create(acArr)
        self.line2[idx]:runAction(seq)

        self.circle3[idx]:setScale(0.01)
        local delay = CCDelayTime:create(delayTime*5)
        local scale = CCScaleTo:create(0.5,1)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(scale)
        local seq=CCSequence:create(acArr)
        self.circle3[idx]:runAction(seq)

        self.lb3[idx]:setScale(0.01)
        local delay = CCDelayTime:create(delayTime*5)
        local scale = CCScaleTo:create(0.5,1)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(scale)
        local seq=CCSequence:create(acArr)
        self.lb3[idx]:runAction(seq)
    end
end

function acAnniversary2Tab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local yPosOffset = 0
        local rotate1Offset = 0
        local rotate2Offset = 0
        if G_isIphone5()==true or G_isIphoneX()==true then
            yPosOffset=1136-960
            rotate1Offset = 8
            rotate2Offset = 10
        end

        local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellHeght-5))
        backSprie:setPosition(ccp((G_VisibleSizeWidth-60)/2,self.cellHeght/2))
        backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
        backSprie:setOpacity(0)

        local acVo=acAnniversary2VoApi:getAcVo() 

        local lsize=35
        if G_isLongLanguage() then
            lsize=25
        end
        for i=1,self.maxPage do
            local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_titleBg.png",CCRect(1,1,19,19),function () end)
            titleBg:setContentSize(CCSizeMake(240,56))
            titleBg:setPosition(ccp((G_VisibleSizeWidth-60)/2,self.cellHeght-(i-1)*self.pageHeight-20))
            titleBg:setAnchorPoint(ccp(0.5,1))
            backSprie:addChild(titleBg)

            local titleLb=GetTTFLabelWrap(getlocal("ac_anniversary2_text"..i),lsize,CCSizeMake(230,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            titleLb:setAnchorPoint(ccp(0.5,0.5))
            titleLb:setPosition(ccp((G_VisibleSizeWidth-60)/2,self.cellHeght-(i-1)*self.pageHeight-46))
            backSprie:addChild(titleLb)
            titleLb:setColor(ccc3(254,228,171))

            local circle1=CCSprite:createWithSpriteFrameName("acAnni_circle.png")
            circle1:setPosition(ccp(240, self.cellHeght-(i-1)*self.pageHeight-210))
            backSprie:addChild(circle1,1)
            self.circle1[i]=circle1

            local width=math.sqrt(math.pow((470-240),2)+math.pow(((375+yPosOffset/2)-210),2))
            local line1=CCSprite:createWithSpriteFrameName("acAnni_line.png")
            line1:setAnchorPoint(ccp(0,0.5))
            line1:setRotation(40+rotate1Offset)
            line1:setPosition(ccp(240, self.cellHeght-(i-1)*self.pageHeight-210))
            backSprie:addChild(line1)
            line1:setScaleX((width)/line1:getContentSize().width)
            self.lineWidth1=(width)/line1:getContentSize().width
            self.line1[i]=line1

            local function format(num)
                if num<10 then
                    return "0" .. num
                else
                    return num
                end
            end

            local time
            local flag = true
            if(i==1)then
                time = acVo.careerinfo[i][1]
            elseif(i==2)then
                if(next(acVo.careerinfo[i])==nil)then
                    time = base.serverTime
                    flag = false
                else
                    time = acVo.careerinfo[i][1]
                end
            elseif(i==4 or i==3)then
                time = base.serverTime
                if(next(acVo.careerinfo[i])==nil)then
                    flag = false
                end
            else
                time = base.serverTime
            end
            local timeTab=os.date("*t",time)
            local text1 = getlocal("ac_anniversary2_text"..i.."_1",{format(timeTab.year),format(timeTab.month),format(timeTab.day),format(timeTab.hour),format(timeTab.min)})

            local circle1Lb=GetTTFLabelWrap(text1,20,CCSizeMake(150,125),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            circle1Lb:setAnchorPoint(ccp(0.5,0.5))
            circle1Lb:setPosition(ccp(240, self.cellHeght-(i-1)*self.pageHeight-210))
            backSprie:addChild(circle1Lb,1)
            circle1Lb:setColor(ccc3(254,228,171))
            self.lb1[i]=circle1Lb

            local circle2=CCSprite:createWithSpriteFrameName("acAnni_circle.png")
            circle2:setPosition(ccp(470, self.cellHeght-(i-1)*self.pageHeight-375-yPosOffset/2))
            backSprie:addChild(circle2,1)
            self.circle2[i]=circle2

            local width=math.sqrt(math.pow((470-195),2)+math.pow(((530+yPosOffset)-(375+yPosOffset/2)),2))
            local line2=CCSprite:createWithSpriteFrameName("acAnni_line.png")
            line2:setAnchorPoint(ccp(0,0.5))
            line2:setRotation(90+60-rotate2Offset)
            line2:setPosition(ccp(470, self.cellHeght-(i-1)*self.pageHeight-375-yPosOffset/2))
            backSprie:addChild(line2)
            line2:setScaleX((width)/line2:getContentSize().width)
            self.lineWidth2=(width)/line2:getContentSize().width
            self.line2[i]=line2

            local data = ""
            if(i==1)then
                data=""
            elseif(i==2)then
                data = acVo.careerinfo[i][2]
            elseif(i==3)then
                if(next(acVo.careerinfo[i])==nil)then
                    data=0
                else
                    data = acVo.careerinfo[i][1]
                end
            elseif(i==4)then
                data = acVo.careerinfo[i][1]
            elseif(i==5)then
                data = acVo.careerinfo[i][1]
            end

            local textType1=2
            if(flag==false and i~=3)then
                textType1=4
            end
            local circle2Lb=GetTTFLabelWrap(getlocal("ac_anniversary2_text"..i.."_"..textType1,{data}),20,CCSizeMake(150,125),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            circle2Lb:setAnchorPoint(ccp(0.5,0.5))
            circle2Lb:setPosition(ccp(470, self.cellHeght-(i-1)*self.pageHeight-375-yPosOffset/2))
            backSprie:addChild(circle2Lb,1)
            circle2Lb:setColor(ccc3(254,228,171))
            self.lb2[i]=circle2Lb

            local circle3=CCSprite:createWithSpriteFrameName("acAnni_circle.png")
            circle3:setPosition(ccp(195, self.cellHeght-(i-1)*self.pageHeight-530-yPosOffset))
            backSprie:addChild(circle3,1)
            self.circle3[i]=circle3

            local textType2=3
            if(flag==false and i~=3)then
                textType2=5
            end
            local circle3Lb=GetTTFLabelWrap(getlocal("ac_anniversary2_text"..i.."_"..textType2),20,CCSizeMake(150,125),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            circle3Lb:setAnchorPoint(ccp(0.5,0.5))
            circle3Lb:setPosition(ccp(195, self.cellHeght-(i-1)*self.pageHeight-530-yPosOffset))
            backSprie:addChild(circle3Lb,1)
            circle3Lb:setColor(ccc3(254,228,171))
            self.lb3[i]=circle3Lb

            local careerBg=LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_commonBg.png",CCRect(24,24,54,4),function () end)
            careerBg:setContentSize(CCSizeMake(230,146))
            careerBg:setPosition(ccp(450,self.cellHeght-(i-1)*self.pageHeight-530-yPosOffset))
            careerBg:setAnchorPoint(ccp(0.5,1))
            backSprie:addChild(careerBg)

            local function careerBtnCallback(tag,object)
                PlayEffect(audioCfg.mouseClick)
                if(flag==false)then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_dayRecharge_no"),30)
                    return 
                end

                local function careerrewardCallback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    print_r(sData,"careerrewardCallback")
                    if ret==true then
                        acVo:updateSpecialData(sData.data.anniversary2)
                        local award={}
                        for k,v in pairs(sData.data.anniversary2.reward) do
                            local obj=FormatItem(v)[1]
                            table.insert(award,obj)
                            G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                        end
                        G_showRewardTip(award,true)
                        self:updateUI()
                    end
                end
                socketHelper:anniversary2_careerreward(i,careerrewardCallback)
            end
            local careerBtn=GetButtonItem("acAnni_newBtn1.png","acAnni_newBtn2.png","acAnni_newBtn2.png",careerBtnCallback,6,getlocal("ac_anniversary2_btn_get"),24,7,9)
            careerBtn:setAnchorPoint(ccp(0.5,0.5))
            local careerMenu=CCMenu:createWithItem(careerBtn)
            careerMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            careerMenu:setPosition(ccp(450,self.cellHeght-(i-1)*self.pageHeight-642-yPosOffset))
            backSprie:addChild(careerMenu)

            if(acVo.cr[i]==1)then
                careerBtn:setEnabled(false)
                local btnLb = tolua.cast(careerBtn:getChildByTag(7),"CCLabelTTF")
                btnLb:setString(getlocal("ac_anniversary2_btn_got"))
            end

            local award=FormatItem(acVo.career[i],nil,true)
            -- print_r(award)
            for j=1,#award do
                local icon,iconScale=G_getItemIcon(award[j],62,true,self.layerNum)
                icon:setTouchPriority(-(self.layerNum-1)*20-5)
                icon:setAnchorPoint(ccp(0,0))
                if(#award==1)then
                    icon:setPosition(ccp(350+65+(j-1)*70,self.cellHeght-(i-1)*self.pageHeight-608-yPosOffset))
                elseif(#award==2)then
                    icon:setPosition(ccp(350+40+(j-1)*70,self.cellHeght-(i-1)*self.pageHeight-608-yPosOffset))
                elseif(#award==3)then
                    icon:setPosition(ccp(350+(j-1)*70,self.cellHeght-(i-1)*self.pageHeight-608-yPosOffset))
                end
                backSprie:addChild(icon)

                local numLabel=GetTTFLabel("x"..award[j].num,18/iconScale)
                numLabel:setAnchorPoint(ccp(1,0))
                numLabel:setPosition(icon:getContentSize().width-10,-5)
                icon:addChild(numLabel,1)
            end

            if(self.actionSign[i]==1)then
                circle1:setScale(0.01)
                circle2:setScale(0.01)
                circle3:setScale(0.01)
                line1:setScale(0.01)
                line2:setScale(0.01)
                circle1Lb:setScale(0.01)
                circle2Lb:setScale(0.01)
                circle3Lb:setScale(0.01)
            end
        end

        cell:addChild(backSprie,1)
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        self.originY = self.tv:getRecordPoint().y
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded" then
        -- print(self.tv:getRecordPoint().y)
        -- local moveDistance = self.tv:getRecordPoint().y-self.originY
        -- local recordPointY = self.tv:getRecordPoint().y
        -- local pageNum=self.maxPage

        -- print(moveDistance)
        -- if(moveDistance>200)then
        --     recordPointY = recordPointY+self.pageHeight
        -- elseif(moveDistance<-200)then
        --     recordPointY = recordPointY-self.pageHeight
        -- end

        -- local recordPoint = self.tv:getRecordPoint()
        -- recordPoint.y = recordPointY
        -- self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acAnniversary2Tab1:updateUI()
    if self==nil or self.bgLayer==nil then
        return
    end
    if(playerVoApi:getPlayerLevel()>=10)then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
        self:refreshPageBtn()
    end
end

function acAnniversary2Tab1:dispose()
    self.award={}
    
    self.pageBtn={}
    self.pageBtnCur={}
    self.pageBtnNoGet={}

    self.circle1={}
    self.circle2={}
    self.circle3={}
    self.line1={}
    self.line2={}
    self.lb1={}
    self.lb2={}
    self.lb3={}
    self.actionSign={}

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
