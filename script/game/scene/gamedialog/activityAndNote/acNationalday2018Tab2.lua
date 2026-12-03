acNationalday2018Tab2={}


function acNationalday2018Tab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.bgLayer=nil
    self.layerNum=nil
    return nc
end

function acNationalday2018Tab2:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.appear = acNationalday2018VoApi:getAppear()
    self.num=acNationalday2018VoApi:getNumOfDay()
    if self.appear > 1 then
        self.id = acNationalday2018VoApi:getNumDayOfActive()--所选第几天
        self.taskList=acNationalday2018VoApi:getDayOfTask(self.id)
        self.cellNum=SizeOfTable(self.taskList)
        self:showContent()
    else
        self:initLayer()
    end
    return self.bgLayer
end

function acNationalday2018Tab2:initLayer()
    self.list={}
    self.dlist={}
    for i=1,self.num do
        local atDialog=acNationalday2018Task:new(self)
        local layer=atDialog:init(self.layerNum,i)
        self.bgLayer:addChild(layer,1)

        layer:setPosition(ccp(0,0))

        self.list[i]=layer
        self.dlist[i]=atDialog
    end

    local function moveHalder()
        local i=self.page
        if self.dlist and self.dlist[i] and self.dlist[i].tv then
            if self.dlist[i].tv:getScrollEnable()==true and self.dlist[i].tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
    end

    require "luascript/script/componet/pageDialog"
    self.taskLayer=pageDialog:new()
    local page=acNationalday2018VoApi:getNumDayOfActive()
    -- print("++++++++page,num",page,self.num)
    if page>self.num then
        self.page=1
    else
        self.page=page
    end
    
    local isShowBg=false
    local isShowPageBtn=true
    local function onPage(topage)
        self.curTankTab=self.dlist[topage]
        self.page=topage
    end
    local posY=G_VisibleSizeHeight-160-40
    local leftBtnPos=ccp(40,posY)
    local rightBtnPos=ccp(self.bgLayer:getContentSize().width-40,posY)
    local pageLayer=self.taskLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight),CCRect(20, 20, 10, 10),self.bgLayer,ccp(0,0),self.layerNum,self.page,self.list,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,moveHalder)
    self.curTankTab=self.dlist[1]
end

function acNationalday2018Tab2:hidePageLayer()
    if self and self.taskLayer then
        if self.taskLayer.hide then
            self.taskLayer:hide()
        end
    end
end
function acNationalday2018Tab2:showPageLayer()
    if self and self.taskLayer then
        if self.taskLayer.show then
            self.taskLayer:show()
        end
    end
end

function acNationalday2018Tab2:refresh()
    if self.dlist then
        local page=acNationalday2018VoApi:getNumDayOfActive()
        local panel = self.dlist[page]
        if panel then
            panel:refresh()
        end
    end
    if self.btnTv and self.tv then
        self.id = acNationalday2018VoApi:getNumDayOfActive()
        self:updateUI()
    end
end

function acNationalday2018Tab2:showContent()
    --上部分按钮
    local function callBack(...)
        return self:eventHandlerForBtn(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.btnTv = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(600,100), nil)
    self.btnTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.btnTv:setPosition(ccp(20, G_VisibleSizeHeight-250))
    self.btnTv:setMaxDisToBottomOrTop(0)
    self.bgLayer:addChild(self.btnTv)
    
    --中间部分
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local taskLayer = CCSprite:create("public/acn_nationalday2018_tab2Bg_v2.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    taskLayer:setAnchorPoint(ccp(0.5,1))
    taskLayer:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-260))
    self.bgLayer:addChild(taskLayer)
    
    local taskLbBg = LuaCCScale9Sprite:createWithSpriteFrameName("acNationalday2018_lbBg.png",CCRect(28, 22, 2, 2),function ()end)
    taskLayer:addChild(taskLbBg)
    taskLbBg:setAnchorPoint(ccp(0,0.5))
    taskLbBg:setPosition(ccp(0,60))

    self.desLabelBg = LuaCCScale9Sprite:createWithSpriteFrameName("acNationalday2018_lbBg.png",CCRect(28, 22, 2, 2),function ()end)
    taskLayer:addChild(self.desLabelBg)
    self.desLabelBg:setAnchorPoint(ccp(0,0.5))
    self.desLabelBg:setPosition(ccp(0,taskLayer:getContentSize().height-55))

    local lbWidth,lbFontSize = 500,G_getLS(24,18)
    local taskLb = GetTTFLabel(getlocal("ac_nationalday2018_lb7"),lbFontSize)
    if taskLb:getContentSize().width > lbWidth then
        taskLb=GetTTFLabelWrap(getlocal("ac_nationalday2018_lb7"),lbFontSize,CCSizeMake(lbWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    end
    taskLb:setAnchorPoint(ccp(0,0.5))
    taskLb:setPosition(ccp(10,taskLbBg:getPositionY()))
    taskLayer:addChild(taskLb)
    taskLbBg:setContentSize(CCSizeMake(taskLb:getContentSize().width+20,taskLb:getContentSize().height+20))
    
    local desStr = getlocal("activity_chunjiepansheng_taskdesTitle".. self.id .. "_ver2")
    self.desLabel = GetTTFLabelWrap(desStr,lbFontSize,CCSizeMake(lbWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    local desLabel2 = GetTTFLabel(desStr,lbFontSize)
    local desLabelBgW = math.min(desLabel2:getContentSize().width,lbWidth) + 20
    self.desLabel:setAnchorPoint(ccp(0,0.5))
    self.desLabel:setPosition(ccp(10,self.desLabelBg:getPositionY()))
    taskLayer:addChild(self.desLabel)
    self.desLabel:setColor(G_ColorYellow2)
    self.desLabelBg:setContentSize(CCSizeMake(desLabelBgW,self.desLabel:getContentSize().height+20))

    local numTaskOfOver=acNationalday2018VoApi:getTaskProgress(self.id)
    local taskStr=numTaskOfOver .. "/" .. self.cellNum
    local progressStr=getlocal("ac_nationalday2018_lb8",{taskStr})

    local progressLb=GetTTFLabelWrap(progressStr,G_getLS(20,18),CCSizeMake(G_VisibleSizeWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    progressLb:setAnchorPoint(ccp(0,0.5))
    progressLb:setPosition(ccp(10,15))
    taskLayer:addChild(progressLb)
    self.progressLb=progressLb

    local giftW=taskLayer:getContentSize().width-90
    local guangSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
    guangSp1:setPosition(giftW,taskLayer:getContentSize().height/2)
    taskLayer:addChild(guangSp1)

    guangSp1:setVisible(false)
    self.guangSp1=guangSp1

    local function touchReward()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        
        local flag = acNationalday2018VoApi:isCanGetCurReward(self.id,self.cellNum)

        local reward = acNationalday2018VoApi:getDayOfTaskReward(self.id)
        local rewardItem=FormatItem(reward.r,true,true)

        if flag==2 then
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                    if self and self.bgLayer and ret==true and sData.data.nationalday2018 then
                        acNationalday2018VoApi:update(sData.data.nationalday2018)
                        FormatItem2(sData.data.nationalday2018.reward,true,true)

                        self.guangSp1:setVisible(false)
                        self.guangSp1:stopAllActions()
                        self:updateUI()
                        self:daDian(3)
                    end
                end
                socketHelper:nationalday2018_jdreward(self.id,callback)
            return
        end
        
        acNationalday2018VoApi:showSmallDialog(true,true,self.layerNum+1,getlocal("activity_chunjiepansheng_canReward1"),"TankInforPanel.png",CCSizeMake(500,570),CCRect(130, 50, 1, 1),rewardItem)
    end
    local rewardSp = LuaCCSprite:createWithSpriteFrameName("achdwy_box.png",touchReward)
    rewardSp:setTouchPriority(-(self.layerNum-1)*20-7)
    rewardSp:setPosition(giftW,taskLayer:getContentSize().height/2)
    taskLayer:addChild(rewardSp)
    rewardSp:setScale(0.8)
    
    local libaoLbBg = LuaCCScale9Sprite:createWithSpriteFrameName("acNationalday2018_lbBg.png",CCRect(28, 22, 2, 2),function ()end)
    libaoLbBg:setContentSize(CCSizeMake(150,50))
    taskLayer:addChild(libaoLbBg)
    libaoLbBg:setAnchorPoint(ccp(0.5,0.5))
    libaoLbBg:setPosition(ccp(giftW+5,30))

    local libaoLb=GetTTFLabelWrap("",G_getLS(22,18),CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    libaoLb:setAnchorPoint(ccp(0.5,0.5))
    libaoLb:setColor(G_ColorGreen)
    libaoLb:setPosition(ccp(giftW+5,30))
    taskLayer:addChild(libaoLb)
    self.libaoLb=libaoLb

    self:refreshLibaoLb()

    --下面tableView
    local function callback( ... )
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callback)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-60,taskLayer:getPositionY()-taskLayer:getContentSize().height-100),nil)
    self.tv:setPosition(ccp(30,90))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    local libaoLb=GetTTFLabelWrap(getlocal("ac_nationalday2018_lb2"),G_getLS(22,18),CCSizeMake(580,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    libaoLb:setAnchorPoint(ccp(0.5,0.5))
    libaoLb:setColor(G_ColorYellow)
    libaoLb:setPosition(ccp(G_VisibleSizeWidth*0.5,60))
    self.bgLayer:addChild(libaoLb,2)
end

function acNationalday2018Tab2:eventHandlerForBtn(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(80*self.num,100)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local function clkFun(a,b,c)
        local tag=c
        if tag==self.id then
            return
        end
        self.id=tag
        self:updateUI()
    end
    local startX = math.max(0,(600 - 80 * self.num)*0.5)
    for i=1,self.num do
        local btnPic=""
        local fcolor
        local btnLby=0
        if i==self.id then
            btnLby=8
            btnPic="achdwy_btn2.png"
            fcolor=ccc3(255,255,255)
        else
            btnPic="achdwy_btn1.png"
            fcolor=ccc3(47,135,212)
        end
        local btn = LuaCCSprite:createWithSpriteFrameName(btnPic,clkFun)
        local btnX=startX+40+(i-1)*80
        btn:setAnchorPoint(ccp(0.5,0))
        btn:setTag(i)
        btn:setTouchPriority(-(self.layerNum-1)*20-4)
        btn:setPosition(btnX, 0)
        cell:addChild(btn)

        local btnLb = GetTTFLabel(getlocal("ac_hqwy_lab8",{i}),G_getLS(20,16))
        btnLb:setAnchorPoint(ccp(0.5,0))
        btnLb:setPosition(btnX,25+btnLby)
        btnLb:setColor(fcolor)
        cell:addChild(btnLb,2)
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


function acNationalday2018Tab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
         return self.cellNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(G_VisibleSizeWidth-60,160)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local index=idx+1
        local cellH = 160
        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acFqdzz_rank_list_bg.png",CCRect(12, 12, 96, 96),function()end)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, cellH-5))
        backSprie:setAnchorPoint(ccp(0,0))
        backSprie:setIsSallow(false)
        backSprie:setPosition(0,0)
        cell:addChild(backSprie,1)

        local bsH = backSprie:getContentSize().height
        local vo=acNationalday2018VoApi:getAcVo()
        local strWidthSize2 = G_getLS(90,20)
        local lbWidthSize2 = CCSizeMake(G_getLS(140,250),0)
        local typeTb=self.taskList[index]
        local titleStr1
        local titleStr2
        local tkNum = acNationalday2018VoApi:getDayOfTk(self.id,index)[1]
        local lbSize=CCSizeMake(G_VisibleSizeWidth-100,0)
        if tkNum>typeTb.num then
            tkNum=typeTb.num
        end
        -- return 1:已结束 2:能领取 3:已领取 4:前往
        local flag,flag2 = acNationalday2018VoApi:getTaskState(self.id,index,typeTb.type,typeTb.limit)

        local curN=FormatNumber(tkNum)
        local maxN=FormatNumber(typeTb.num)
        -- 在api写一个方法，知道完成多少次了
        titleStr1=getlocal("activity_chunjiepansheng_" .. typeTb.type .. "_title",{curN,maxN})
        if flag==3 or flag2~=nil then
            titleStr1=getlocal("activity_chunjiepansheng_" .. typeTb.type .. "_title",{maxN,maxN})
        end
        local lbStarWidth=15
        local desSz = G_getLS(20,18)
        local titleLb

        local addY0=0
        if typeTb.type=="hf" then
            addY0=-10

            titleLb=GetTTFLabelWrap(titleStr1,G_getLS(22,16),CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            titleLb:setAnchorPoint(ccp(0,0.5))
            titleLb:setPosition(ccp(130,backSprie:getContentSize().height/2))
            backSprie:addChild(titleLb)

            local function touchReward()
                local rewardItem=FormatItem(self.taskList[index].r,nil,true)
                acNationalday2018VoApi:showSmallDialog(true,true,self.layerNum+1,getlocal("activity_chunjiepansheng_canReward"),"TankInforPanel.png",CCSizeMake(500,570),CCRect(130, 50, 1, 1),rewardItem)
            end

            local giftSp = LuaCCSprite:createWithSpriteFrameName("giftBox.png",touchReward)
            giftSp:setTouchPriority(-(self.layerNum-1)*20-3)
            giftSp:setAnchorPoint(ccp(0,0.5))
            giftSp:setPosition(20,backSprie:getContentSize().height/2)
            giftSp:setScale(0.8)
            backSprie:addChild(giftSp)
        else
            local titleBkg = LuaCCSprite:createWithSpriteFrameName("achdwy_titleBkg.png",function()end)
            titleBkg:setAnchorPoint(ccp(0,1))
            titleBkg:setPosition(2,bsH-2)
            backSprie:addChild(titleBkg)

            titleLb=GetTTFLabelWrap(titleStr1,desSz,CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            titleLb:setAnchorPoint(ccp(0,0.5))
            titleLb:setPosition(ccp(lbStarWidth,bsH-20))
            backSprie:addChild(titleLb)
        end

        local desH=cellH  - titleLb:getContentSize().height-20-lbStarWidth
        local rewardItem=FormatItem(self.taskList[index].r,nil,true)
        local taskW=0
        local midW = 85
        if typeTb.type~="hf" then
            local ink = 0
            for k,v in pairs(rewardItem) do
                ink=k
                local function checkTvScroll()
                    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        propInfoDialog:create(sceneGame,v,self.layerNum+1,nil,nil,nil,nil,nil,nil,true)
                    end
                    return false
                end
                local icon = G_getItemIcon(v,100,true,self.layerNum+1,checkTvScroll,self.tv)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                backSprie:addChild(icon)
                icon:setAnchorPoint(ccp(0,0.5))
                icon:setPosition(k*(midW+5)-70, desH/2)
                local scale=midW/icon:getContentSize().width
                icon:setScale(scale)
                taskW=k*100


                local numLabel=GetTTFLabel("x"..FormatNumber(v.num),22)
                numLabel:setAnchorPoint(ccp(1,0))
                numLabel:setPosition(icon:getContentSize().width-5, 5)
                numLabel:setScale(1/scale)
                icon:addChild(numLabel,1)
            end
        end

        if flag==4 then
            local function goTiantang()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end

                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    G_goToDialog(typeTb.type,4,true)
                end
            end
            local function buyGems()
                vipVoApi:showRechargeDialog(self.layerNum+1)
            end
            local function buyFun()
                local costNum=tonumber(typeTb.num)
                local function buyFun2()
                    local function realSwitchSubTab(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if self and self.bgLayer and ret==true and sData.data.nationalday2018 then
                            playerVoApi:setGems(playerVoApi:getGems()-typeTb.num)
                            acNationalday2018VoApi:update(sData.data.nationalday2018)
                            FormatItem2(sData.data.nationalday2018.reward,true,true)
                            self:daDian(1)
                            self:updateUI()
                        end
                    end

                    if playerVo.gems<costNum then
                        local num=costNum-playerVo.gems
                        local smallD=smallDialog:new()
                        smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{costNum,playerVo.gems,num}),nil,self.layerNum+1)
                    else
                        socketHelper:nationalday2018_treward(self.id,index,realSwitchSubTab)
                    end
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyFun2,getlocal("dialog_title_prompt"),getlocal("ac_lighttower_tab2_buy_tip",{costNum}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
            end
            local goItem
            if typeTb.type=="hf" then
                goItem=GetButtonItem("common_cb_btn.png","common_cb_btnDown.png","common_cb_btnDown.png",buyFun,nil,getlocal("buy"),25)

                local goldSp = LuaCCSprite:createWithSpriteFrameName("IconGold.png",function()end)
                goldSp:setAnchorPoint(ccp(1,0))
                goldSp:setPosition(backSprie:getContentSize().width-95,desH/2+10+addY0+30)
                backSprie:addChild(goldSp)

                local goldLb=GetTTFLabel(typeTb.num,22)
                goldLb:setAnchorPoint(ccp(0,0))
                goldLb:setPosition(goldSp:getPositionX(), goldSp:getPositionY()+2)
                backSprie:addChild(goldLb)
            else
                goItem=GetButtonItem("common_cb_btn.png","common_cb_btnDown.png","common_cb_btnDown.png",goTiantang,nil,getlocal("activity_heartOfIron_goto"),25)
            end
            
            goItem:setScale(0.8)
            local goBtn=CCMenu:createWithItem(goItem);
            goBtn:setTouchPriority(-(self.layerNum-1)*20-2);
            goBtn:setPosition(ccp(backSprie:getContentSize().width-90,desH/2+10+addY0))
            backSprie:addChild(goBtn)
        elseif flag==3 then
            local alreadyLb=GetTTFLabelWrap(getlocal("activity_hadReward"),25,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            alreadyLb:setAnchorPoint(ccp(0.5,0.5))
            alreadyLb:setColor(G_ColorGreen)
            alreadyLb:setPosition(ccp(backSprie:getContentSize().width-90,desH/2+addY0+20))
            backSprie:addChild(alreadyLb)
        elseif flag==2 then
            local function rewardTiantang()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end

                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    local function realSwitchSubTab(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if self and self.bgLayer and ret==true and sData.data.nationalday2018 then
                            acNationalday2018VoApi:update(sData.data.nationalday2018)
                            FormatItem2(sData.data.nationalday2018.reward,true,true)
                            self:updateUI()
                            self:daDian(2)
                        end
                    end
                    socketHelper:nationalday2018_treward(self.id,index,realSwitchSubTab)
                end
            end
            local rewardItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",rewardTiantang,nil,getlocal("ac_allianceshare_lab4",{acNationalday2018VoApi:getDayOfTk(self.id,index)[2]}),25)
            rewardItem:setScale(0.8)
            local rewardBtn=CCMenu:createWithItem(rewardItem);
            rewardBtn:setTouchPriority(-(self.layerNum-1)*20-2);
            rewardBtn:setPosition(ccp(backSprie:getContentSize().width-90,desH/2+10+addY0))
            backSprie:addChild(rewardBtn)
        elseif flag==1 then
            local endLb=GetTTFLabelWrap(getlocal("dailyAnswer_tab1_question_title3"),25,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            endLb:setAnchorPoint(ccp(0.5,0.5))
            endLb:setColor(G_ColorRed)
            endLb:setPosition(ccp(backSprie:getContentSize().width-90,desH/2+addY0+20))
            backSprie:addChild(endLb)
        elseif flag==5 then
            local noStartLb=GetTTFLabelWrap(getlocal("local_war_stage_1"),25,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            noStartLb:setAnchorPoint(ccp(0.5,0.5))
            noStartLb:setColor(G_ColorRed)
            noStartLb:setPosition(ccp(backSprie:getContentSize().width-90,desH/2+addY0+20))
            backSprie:addChild(noStartLb)
        end
        
        if flag==2 or flag==4 then
            local limitLb=GetTTFLabel(getlocal("ac_nationalday2018_lb3",{typeTb.limit-acNationalday2018VoApi:getDayOfTk(self.id,index)[3],typeTb.limit}),22)
            limitLb:setAnchorPoint(ccp(1,1))
            limitLb:setPosition(backSprie:getContentSize().width-30,cellH-15)
            backSprie:addChild(limitLb)
            limitLb:setColor(G_ColorYellowPro)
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

-- 领奖时刷新
function acNationalday2018Tab2:refreshTvAndProgress()

    local numTaskOfOver=acNationalday2018VoApi:getTaskProgress(self.id)
    local taskStr=numTaskOfOver .. "/".. self.cellNum
    local progressStr=getlocal("ac_nationalday2018_lb8",{taskStr})

    
    self.progressLb:setString(progressStr)

    self:refreshLibaoLb()
end

-- 刷新礼包lb
function acNationalday2018Tab2:refreshLibaoLb()
    local flag = acNationalday2018VoApi:isCanGetCurReward(self.id,self.cellNum)
    local libaoStr=""
    local color
    if flag==1 then
        libaoStr=getlocal("activity_chunjiepansheng_click_kan")
        color=G_ColorWhite
    elseif flag==2 then
        libaoStr=getlocal("daily_scene_get")
        color=G_ColorGreen
    elseif flag==3 then
        libaoStr=getlocal("activity_hadReward")
        color=G_ColorGreen
    elseif flag==4 then
        libaoStr=getlocal("dailyAnswer_tab1_question_title3")
        color=G_ColorRed
    end
    self.libaoLb:setString(libaoStr)
    self.libaoLb:setColor(color)

    if flag==2 then
        self.guangSp1:setVisible(true)
        local rotateBy = CCRotateBy:create(4,360)
        local reverseBy = rotateBy:reverse()
        self.guangSp1:runAction(CCRepeatForever:create(rotateBy))
    end
end

function acNationalday2018Tab2:updateUI()
    if self.id then
        self.taskList=acNationalday2018VoApi:getDayOfTask(self.id)
        self.cellNum=SizeOfTable(self.taskList)

        local desStr = getlocal("activity_chunjiepansheng_taskdesTitle".. self.id .. "_ver2")
        self.desLabel:setString(desStr)
        local desLabel2 = GetTTFLabel(desStr,G_getLS(24,18))
        local desLabelBgW = math.min(desLabel2:getContentSize().width,self.desLabel:getContentSize().width) + 20
        self.desLabelBg:setContentSize(CCSizeMake(desLabelBgW,self.desLabel:getContentSize().height+20))

        if self.btnTv then
            local recordPoint=self.btnTv:getRecordPoint()
            self.btnTv:reloadData()
            self.btnTv:recoverToRecordPoint(recordPoint)
        end
        if self.tv then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)            
        end
        self:refreshTvAndProgress()
    end
end


function acNationalday2018Tab2:daDian(type)
 --    u    购买礼包次数（ac_nationalday2018_1）
 --    u    任务完成次数（ac_nationalday2018_2）
 --    u    进度任务完成次数（ac_nationalday2018_3）

    local events={}
    events["ac_nationalday2018_"..type]={type=1,value=1}
    statisticsHelper:behaviorEvents(events)
end

function acNationalday2018Tab2:dispose()
    if self.dlist then
        for k,v in pairs(self.dlist) do
            if v and v.dispose then
                v:dispose()
            end
        end
    end
    if self and self.taskLayer and self.taskLayer.dispose then
        self.taskLayer:dispose()
    end
    self.list=nil
    self.dlist=nil
    self.taskLayer=nil
    self.curTankTab=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.appear = nil
    self.btnTv = nil
    self.tv = nil
    self.id = nil
    self.taskList = nil
    self.cellNum = nil
    self.desLabel = nil
    self.desLabelBg = nil
end
