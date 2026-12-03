acLabordayTab3 ={}
function acLabordayTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acLabordayTab3:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum

    self:initTableView()
    return self.bgLayer
end

function acLabordayTab3:initTableView()
    self:initTitle()

    local acVo=acLabordayVoApi:getAcVo()
    self.cellLen=SizeOfTable(acVo.taskList)
    self.tvW=G_VisibleSizeWidth-60
    self.tvH=G_VisibleSizeHeight-350-40

    local sy=G_VisibleSizeHeight-380
    if G_isIphone5()==false and G_isIphoneX() == false then
        sy=G_VisibleSizeHeight-350
    end

    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,sy),nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(30,35))
    -- self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:updateUI()
end

function acLabordayTab3:initTitle()
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)
    -- backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acLabordayVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local descStr="ac_laborday_desc3"
    local version = acLabordayVoApi:getAcVo().cfg
    if version and version>1 and version == 2 then
        descStr="ac_laborday_desc3_v"..version
    end
    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal(descStr),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local tabStr={"\n",getlocal("ac_laborday_tab3_info2"),getlocal("ac_laborday_tab3_info1",{getlocal("ac_laborday_tab3")}),"\n"}
        local version = acLabordayVoApi:getAcVo().cfg
        if version and version>1 and version == 2 then
              tabStr={"\n",getlocal("ac_laborday_tab3_info2"),getlocal("ac_laborday_tab3_info1",{getlocal("ac_laborday_tab3_v"..version)}),"\n"}
        end

        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)
end

function acLabordayTab3:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(self.tvW,self.tvH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acLabordayVoApi:getAcVo()

    local listBg=CCSprite:createWithSpriteFrameName("acFightRank_header.png")
    listBg:setAnchorPoint(ccp(0.5,1))
    listBg:setPosition(ccp(self.tvW*0.5,self.tvH-5))
    cell:addChild(listBg,2)


    local titleLb = GetTTFLabel(getlocal("ac_laborday_tab3"),G_getLS(25,18))
    local version = acLabordayVoApi:getAcVo().cfg
    if version and version>1 and version == 2 then
        titleLb = GetTTFLabel(getlocal("ac_laborday_tab3_v"..version),G_getLS(25,18))
    end

    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(listBg:getContentSize().width*0.5,listBg:getContentSize().height*0.5))
    listBg:addChild(titleLb)

    local descStr="ac_laborday_tab3_lab3"
    local version = acLabordayVoApi:getAcVo().cfg
    if version and version>1 and version == 2 then
        descStr="ac_laborday_tab3_lab3_v"..version
    end
    local curJFLb = GetTTFLabel(getlocal(descStr,{vo.s}),G_getLS(20,18))
    curJFLb:setAnchorPoint(ccp(0.5,1))
    curJFLb:setPosition(ccp(self.tvW*0.5,self.tvH-55))
    cell:addChild(curJFLb,2)

    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    backSprie:setContentSize(CCSizeMake(self.tvW-10,350))
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setPosition(ccp(5,self.tvH-listBg:getContentSize().height*0.3))
    cell:addChild(backSprie)
    
    self:addJFRd(backSprie)
    local addH=0
    if G_isIphone5()==false and G_isIphoneX() == false then
        addH=30
    end
    self:pushRes(cell,vo.shopList,backSprie:getPositionY()-backSprie:getContentSize().height-150+addH)
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acLabordayTab3:addJFRd(bkg)
    local vo=acLabordayVoApi:getAcVo()
    for k,v in pairs(vo.gift) do
        local rd=FormatItem(v.gift)[1]
        local sxIdx=(k-1)%5
        local syIdx=math.ceil(k/5)
        if syIdx==2 then
            sxIdx=4-sxIdx
        end
        local sx=10+sxIdx*120
        local sy=bkg:getContentSize().height-syIdx*150

        local iconSp,iconScale
        if vo.s>=v.rechargeNum then
            local function callFun(tag)
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.laborday then
                        acLabordayVoApi:updata(sData.data.laborday)
                        FormatItem2(sData.data.reward,true,true)
                        if tag==5 then
                            self:daDian(3)
                        elseif tag==8 then
                            self:daDian(4)
                        elseif tag==10 then
                            self:daDian(5)
                        end
                        self:updateUI()
                    end
                end
                socketHelper:laborday_sreward(tag,realSwitchSubTab)
            end
            iconSp,iconScale = G_getItemIcon(rd,60,false,self.layerNum+1,callFun,nil,nil,nil,k)
        else
            iconSp,iconScale = G_getItemIcon(rd,60,true,self.layerNum+1)
        end
        iconSp:setAnchorPoint(ccp(0,0))
        iconSp:setPosition(ccp(sx,sy))
        iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
        bkg:addChild(iconSp)

        local numBkg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
        numBkg:setContentSize(CCSizeMake(50,20))
        numBkg:setAnchorPoint(ccp(1,0))
        -- numBkg:setScale(1/iconScale)
        numBkg:setPosition(iconSp:getContentSize().width-5,5)
        iconSp:addChild(numBkg)

        local numLb = GetTTFLabel("x"..FormatNumber(rd.num),16)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(iconSp:getContentSize().width-5,5)
        numLb:setScale(1/iconScale)
        iconSp:addChild(numLb)

        local jfLb = GetTTFLabel(v.rechargeNum,20)
        jfLb:setAnchorPoint(ccp(0.5,1))
        jfLb:setPosition(ccp(iconSp:getPositionX()+30,iconSp:getPositionY()-5))
        bkg:addChild(jfLb)

        local arrowSp = CCSprite:createWithSpriteFrameName("acCM_arrow.png");
        arrowSp:setAnchorPoint(ccp(0.5,0.5));
        arrowSp:setPosition(ccp(sx+90,sy+30))
        bkg:addChild(arrowSp)
        if syIdx==2 then
            arrowSp:setFlipX(true)
        end

        if sxIdx==4 then
            if syIdx==1 then
                arrowSp:setRotation(90)
                arrowSp:setPosition(ccp(sx+30,sy-55))
            else
                arrowSp:setVisible(false)
            end
        end

        if vo.sr[k]==1 then
            local gouSp = CCSprite:createWithSpriteFrameName("monthlysignFreeGetIcon.png");
            gouSp:setAnchorPoint(ccp(0,0));
            gouSp:setPosition(ccp(sx+5,sy+5))
            gouSp:setScale(0.5)
            bkg:addChild(gouSp)
        else
            if vo.s>=v.rechargeNum then
                jfLb:setColor(G_ColorGreen)
            else
                jfLb:setColor(G_ColorRed)
            end
        end
    end
end

function acLabordayTab3:updateUI()
    local vo = acLabordayVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        else
            if self.tv then
              local recordPoint=self.tv:getRecordPoint()
              self.tv:reloadData()
              self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acLabordayTab3:pushRes(inBglayer,list,cellH)
    local strSize2 = G_getLS(24,16)
    if G_getCurChoseLanguage() =="ru" then
        strSize2 =13
    end

    local vo=acLabordayVoApi:getAcVo()
    local picStr = "Icon_BG.png"
    local picNums = 10
    local costNum = "1000"--------------假数据 用配置里的数据 
    local halfNum = "100"
    local picShowPos = G_VisibleSizeWidth-80
    for jj=1,3 do
        local needWidth = 100+5*jj+picShowPos*0.333*(jj-1)
        
        local strHeightPos=nil
        local picScale = nil
        local info=list[jj]
        local costNum = info.showValue
        local halfNum = info.price
        local lastNum = info.limit
        info.left=lastNum-vo.shop[jj]
        local rewardData = FormatItem(info.reward)[1]
        if rewardData and SizeOfTable(rewardData)>0 then
            picStr =rewardData.pic
            picNums =rewardData.num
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
            
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                -- local itemInfo=list[tag]
                -- if itemInfo.left<1 or (itemInfo.isBuy and itemInfo.isBuy==1) then
                --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_double11_buyEndNums",{getlocal("activity_double11_buyEndNums")}),30)
                --     do return end
                -- end
                self:buyHandler(tag)
            end
        end

        local bstr="acOrgiasticday_1.png"
        local sellBtn=GetButtonItem(bstr,bstr,bstr,touch,jj)--------------假数据 用配置里的数据 
        local sellMenu=CCMenu:createWithItem(sellBtn)
        sellMenu:setAnchorPoint(ccp(0.5,1))
        sellMenu:setPosition(ccp(needWidth,cellH-10))
        sellMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        inBglayer:addChild(sellMenu,1)

        local pic = G_getItemIcon(rewardData,100,false)
        pic:setAnchorPoint(ccp(0.5,0.5))
        pic:setPosition(ccp(sellMenu:getPositionX(),sellMenu:getPositionY()+32))
        inBglayer:addChild(pic,1)
        pic:setScale(85/pic:getContentSize().width)
        strHeightPos = sellMenu:getPositionY()-25 --pic:getPositionY()-pic:getContentSize().height*0.5-5
        
        local picNumsStr = GetTTFLabel("x"..picNums,22)
        picNumsStr:setAnchorPoint(ccp(1,0))
        picNumsStr:setPosition(ccp(pic:getPositionX()+40,pic:getPositionY()-40))
        inBglayer:addChild(picNumsStr,2)

        local strBg = CCSprite:createWithSpriteFrameName("BlackAlphaBg.png")
        strBg:setAnchorPoint(ccp(1,0))
        strBg:setOpacity(150)
        strBg:setScaleX((picNumsStr:getContentSize().width+5)/strBg:getContentSize().width)
        strBg:setScaleY((picNumsStr:getContentSize().height-3)/strBg:getContentSize().height)
        strBg:setPosition(ccp(pic:getPositionX()+40,pic:getPositionY()-40))
        inBglayer:addChild(strBg,1)

        if info.left<1 then
            local retimeBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
            retimeBg:setContentSize(CCSizeMake(sellBtn:getContentSize().width,sellBtn:getContentSize().height))
            retimeBg:setAnchorPoint(ccp(0.5,0.5))
            retimeBg:setTouchPriority(-(self.layerNum-1)*20-5)
            retimeBg:setOpacity(200)
            retimeBg:setPosition(ccp(sellMenu:getPositionX(),sellMenu:getPositionY()))
            inBglayer:addChild(retimeBg,12)

            local panicedOver=GetTTFLabelWrap(getlocal("ac_laborday_tab3_lab2"),strSize2,CCSizeMake(80,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            panicedOver:setPosition(ccp(sellMenu:getPositionX(),sellMenu:getPositionY()))
            panicedOver:setAnchorPoint(ccp(0.5,0.5));
            inBglayer:addChild(panicedOver,12)
            panicedOver:setColor(G_ColorRed)
        end

        local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
        goldIcon:setScale(0.8)
        goldIcon:setAnchorPoint(ccp(0,1))
        goldIcon:setPosition(ccp(pic:getPositionX()-50,strHeightPos))
        inBglayer:addChild(goldIcon,1)
        
        local costStr = GetTTFLabel(costNum,22)
        costStr:setAnchorPoint(ccp(0,0.5))
        costStr:setPosition(ccp(goldIcon:getPositionX()+35,strHeightPos+2))
        inBglayer:addChild(costStr,1)
        costStr:setColor(G_ColorRed)

        local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
        rline:setAnchorPoint(ccp(0,0.5))
        rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
        rline:setPosition(ccp(costStr:getPositionX(),strHeightPos))
        inBglayer:addChild(rline,1)

        local costStr2 = GetTTFLabel(halfNum,22)
        costStr2:setAnchorPoint(ccp(0,0.5))
        costStr2:setColor(G_ColorYellow)
        costStr2:setPosition(ccp(costStr:getPositionX(),strHeightPos-20))
        inBglayer:addChild(costStr2,1)

        local lineSp=CCSprite:createWithSpriteFrameName("double11_line.png")
        lineSp:setAnchorPoint(ccp(0.5,0.5))
        lineSp:setScaleX((sellBtn:getContentSize().width-25)/lineSp:getContentSize().width)
        lineSp:setPosition(ccp(pic:getPositionX(),strHeightPos-33))
        inBglayer:addChild(lineSp,1)

        local hasNum = info.left
        local lastStr=getlocal("activity_double11_lastNums",{hasNum})
        if G_isLongLanguage() then
            lastStr="x "..hasNum
        end
        local lastNumsStr = GetTTFLabel(lastStr,strSize2-2)
        lastNumsStr:setAnchorPoint(ccp(0.5,0))
        lastNumsStr:setPosition(ccp(pic:getPositionX(),strHeightPos-70))
        -- lastNumsStr:setColor(ccc3(12, 255, 0))
        inBglayer:addChild(lastNumsStr,1)

        local saleNum = string.format("%.2f",(costNum-halfNum)/costNum)*100
        local sellIcon = CCSprite:createWithSpriteFrameName("double11_bkg_price.png")
        sellIcon:setPosition(ccp(sellMenu:getPositionX()+50,sellMenu:getPositionY()+82))
        sellIcon:ignoreAnchorPointForPosition(false)
        sellIcon:setAnchorPoint(ccp(0.5,0.5))
        sellIcon:setScale(0.8)
        inBglayer:addChild(sellIcon,2)

        local saleNumStr = GetTTFLabel("-"..saleNum.."%",25)
        saleNumStr:setAnchorPoint(ccp(0.5,0.5))
        saleNumStr:setPosition(getCenterPoint(sellIcon))
        sellIcon:addChild(saleNumStr)

        --addbutton
        -- if G_isIphone5()==false and G_isIphoneX() == false then
        --     sy=G_VisibleSizeHeight-350
        -- end
    end
end

function acLabordayTab3:buyHandler(tag)
    local vo=acLabordayVoApi:getAcVo()
    local itemInfo=vo.shopList[tag]
    local rd = FormatItem(itemInfo.reward)[1]
    rd.pic=G_getItemIcon(rd,100,false)
    local cNum=itemInfo.showValue
    local hNum=itemInfo.price
    local lNum=itemInfo.limit-vo.shop[tag]

    local function panicBack()
        if playerVo.gems<hNum then
            local function jumpGemDlg()
                vipVoApi:showRechargeDialog(self.layerNum+1)
            end
            smallDialog:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),jumpGemDlg,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{hNum,playerVo.gems,hNum-playerVo.gems}),nil,self.layerNum+1)
            do return end
        end

        local function callFun(fnx,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.laborday then
                acLabordayVoApi:updata(sData.data.laborday) 
                if sData.data.laborday.reward then
                    FormatItem2(sData.data.laborday.reward,true,true)
                end
                local diffGems = playerVoApi:getGems()-itemInfo.price
                playerVoApi:setValue("gems",diffGems)

                self:daDian(itemInfo.index+5)
                self:updateUI()
            end
        end
        socketHelper:laborday_shopping(itemInfo.index,callFun)
    end 

    require "luascript/script/game/scene/gamedialog/activityAndNote/sellShowSureDialog"
    local td=sellShowSureDialog:new()
    td:init(panicBack,nil,false,cNum,hNum,false,nil,sceneGame,rd,self.layerNum+1,nil,nil,nil,nil,nil,nil,nil,true)
end

function acLabordayTab3:daDian(type)
    -- 领取积分奖励第五层的次数（ac_ fiveone_3）
    -- 领取积分奖励第八层的次数（ac_ fiveone_4）
    -- 领取积分奖励最后的次数（ac_ fiveone_5）
    -- 购买道具1的次数（ac_ fiveone_6）
    -- 购买道具2的次数（ac_ fiveone_7）
    -- 购买道具2的次数（ac_ fiveone_8）
    local events={}
    if type==3 then
        events={ac_fiveone_3={type=1,value=1}}
    elseif type==4 then
        events={ac_fiveone_4={type=1,value=1}}
    elseif type==5 then
        events={ac_fiveone_5={type=1,value=1}}
    elseif type==6 then
        events={ac_fiveone_6={type=1,value=1}}
    elseif type==7 then
        events={ac_fiveone_7={type=1,value=1}}
    elseif type==8 then
        events={ac_fiveone_8={type=1,value=1}}
    end
    statisticsHelper:behaviorEvents(events)
end

function acLabordayTab3:dispose()
end
