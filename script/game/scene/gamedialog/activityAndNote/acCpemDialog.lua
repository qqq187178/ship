acCpemDialog=commonDialog:new()

function acCpemDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acCpemDialog:show()
    local moveTo=CCMoveTo:create(0.2,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
    local function callBack()
        base:cancleWait()

        -- show的动画完成后，需要执行的代码
        if self and self.showCompleted then
            self:showCompleted()
        end
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog+1
    table.insert(base.commonDialogOpened_WeakTb,self)
    local callFunc=CCCallFunc:create(callBack)
    local acArr = CCArray:create()
    acArr:addObject(moveTo)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function acCpemDialog:getTabBtnPic(tabNum)
    return "ac_cpem_tab2.png","ac_cpem_tab1.png"
end

function acCpemDialog:resetTab()
    local index=0
    local sx=(G_VisibleSizeWidth-580)*0.5+self.allTabs[1]:getContentSize().width*0.5+10
    local sy=G_VisibleSizeHeight-(G_VisibleSizeHeight-820)*0.5-60
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(sx,sy)
        elseif index==1 then
            tabBtnItem:setPosition(sx+193,sy)
        elseif index==2 then
            tabBtnItem:setPosition(sx+385,sy)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
end

function acCpemDialog:tabClick(idx)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx

            if idx~=2 then
                self.tickNum=0
                self.refreshItem=nil
            end
            self:refreshUI()
        else
            v:setEnabled(true)
        end
    end
end

function acCpemDialog:tabClickColor(idx)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(ccc3(255,254,244))
         else
            v:setEnabled(true)
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(ccc3(87,182,236))

         end
    end
end

function acCpemDialog:showDialog(layerNum)
    local vo=acCpemVoApi:getAcVo()
    local function callFun()
        self.isToday=acCpemVoApi:isToday()

        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/taskTab3Img.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acCpem.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newTopImages.plist")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

        local openDialog=acCpemDialog:new()
        local tabTb = {getlocal("ac_cpem_tab1"),getlocal("ac_cpem_tab2"),getlocal("ac_cpem_tab3")}
        local vd = openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_Wcguess2_title"),true,layerNum);
        sceneGame:addChild(vd,layerNum)
    end

    if vo.section==nil then
        G_getActiveList(callFun)
    else 
        callFun()
    end
end

function acCpemDialog:initTableView()

    local vo=acCpemVoApi:getAcVo()
    local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    blackBkg:setTouchPriority(-(self.layerNum-1)*20-2)
    blackBkg:setAnchorPoint(ccp(0,0))
    blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBkg:setOpacity(220)
    blackBkg:setPosition(ccp(0,0))
    self.bgLayer:addChild(blackBkg)

    self.bkgW=608
    self.bkgH=885
    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("acAnniversary3_big_bg.png",CCRect(304, 80, 1, 1),function()end)
    bkg:setContentSize(CCSizeMake(self.bkgW,self.bkgH))
    bkg:setAnchorPoint(ccp(0.5,0.5))
    bkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    self.bgLayer:addChild(bkg)
    self.bkg=bkg

    local maskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    maskBkg:setContentSize(CCSizeMake(self.bkgW,self.bkgH-120))
    maskBkg:setAnchorPoint(ccp(0,0))
    maskBkg:setPosition(ccp(9999,0))
    maskBkg:setOpacity(200)
    self.bkg:addChild(maskBkg,30)
    maskBkg:setTouchPriority(-(self.layerNum-1)*20-15)
    maskBkg:setIsSallow(true)
    self.maskBkg=maskBkg

    local maskLb=GetTTFLabel(getlocal("activity_over"),30)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setColor(G_ColorRed)
    maskLb:setPosition(ccp(maskBkg:getContentSize().width*0.5,maskBkg:getContentSize().height*0.5))
    maskBkg:addChild(maskLb)

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.bgLayer:setOpacity(0)
    self.closeBtn:setOpacity(0)
    self.titleLabel:setString("")

    local tlb = GetTTFLabel(getlocal("ac_cpem_title"),G_getLS(G_mainTitleSize,20))
    tlb:setAnchorPoint(ccp(0.5,1))
    tlb:setPosition(ccp(self.bkgW*0.5,self.bkgH-15))
    self.bkg:addChild(tlb)

    local function cfun()
        self:close()
    end
    local cBtnItem=GetButtonItem("acAnniversary3_exit1.png","acAnniversary3_exit2.png","acAnniversary3_exit2.png",cfun)
    cBtnItem:setAnchorPoint(ccp(1,1))
    local cBtn = CCMenu:createWithItem(cBtnItem)
    cBtn:setPosition(self.bkgW-35,self.bkgH-5)
    cBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    bkg:addChild(cBtn,2)

    local function touch(tag,object)
        local tabStr={""}
        if self.selectedTabIndex==0 then
            tabStr={"\n",getlocal("ac_cpem_lab1_info3",{vo.changeSpace}),"",getlocal("ac_cpem_lab1_info2"),"",getlocal("ac_cpem_lab1_info1"),"\n"}
        elseif self.selectedTabIndex==1 then
            tabStr={"\n",getlocal("ac_cpem_lab2_info3"),"",getlocal("ac_cpem_lab2_info2"),"",getlocal("ac_cpem_lab2_info1"),"\n"}
        elseif self.selectedTabIndex==2 then
            local rewardTip = self:getRankRewardStr()
            tabStr={"\n",rewardTip,"\n",getlocal("award"),"\n",getlocal("ac_cpem_lab3_info3"),"",getlocal("ac_cpem_lab3_info2",{vo.rLimit,vo.rNumLimit}),"",getlocal("ac_cpem_lab3_info1"),"\n"}
        end

        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_getLS(20,16))
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("acAnniversary3_info1.png","acAnniversary3_info2.png","acAnniversary3_info2.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0,1))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(35, self.bkgH-10))
    bkg:addChild(menuDesc)

    self.tvLen=0
    self.tvH=self.bkgH-130
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bkgW,self.tvH),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,5))
    self.bkg:addChild(tv)
    self.tv=tv

    self:tabClick(0)

    return self.bgLayer
end

function acCpemDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.tvLen
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.bkgW,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    if self.selectedTabIndex==0 then
        self:showTab1(cell)
    elseif self.selectedTabIndex==1 then
        self:showTab2(cell)
    elseif self.selectedTabIndex==2 then
        self:showTab3(cell)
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

function acCpemDialog:showTab1(cell)
    local vo=acCpemVoApi:getAcVo()
    local function initBossInfo(sy)
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local tankBg = CCSprite:create("public/accpemBkg.jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        
        tankBg:setAnchorPoint(ccp(0.5,1))
        tankBg:setPosition(self.bkgW*0.5,sy)
        tankBg:setScaleX( (self.bkgW-20)/tankBg:getContentSize().width )
        cell:addChild(tankBg)

        local cellBkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_cpem_bkg2.png",CCRect(25, 25, 5, 5),function () end)
        cellBkg:setContentSize(CCSizeMake(self.bkgW-20, 180))
        cellBkg:setAnchorPoint(ccp(0, 1))
        cellBkg:setPosition(10,sy)
        cell:addChild(cellBkg)

        local descLb = GetTTFLabelWrap(getlocal("ac_cpem_lab10",{vo.changeSpace}),G_getLS(25,20),CCSizeMake(self.bkgW-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0.5,1))
        descLb:setPosition(self.bkgW*0.5,sy-10)
        cell:addChild(descLb)

        local numLb = GetTTFLabel(getlocal("ac_cpem_lab6",{vo.bossnum}),25)
        numLb:setAnchorPoint(ccp(0.5,1))
        numLb:setColor(ccc3(101,227,254))
        numLb:setPosition(self.bkgW*0.5,descLb:getPositionY()-40)
        cell:addChild(numLb)

        local percentStr=vo.LEFTHP.."/"..vo.HP
        local per=(vo.LEFTHP/vo.HP)*100
        AddProgramTimer(cell,ccp(self.bkgW*0.5,numLb:getPositionY()-60),11,12,percentStr,"player_barBgGreen.png","player_barGreen.png",13,1,1)
        local timerSpriteLv=tolua.cast(cell:getChildByTag(11),"CCProgressTimer")
        timerSpriteLv:setPercentage(per)
        progressLb=tolua.cast(timerSpriteLv:getChildByTag(12),"CCLabelTTF")
        local loadingBarBg = tolua.cast(cell:getChildByTag(13),"CCSprite")

        timerSpriteLv:setScaleX(1.6)
        progressLb:setScaleX(0.6)
        loadingBarBg:setScaleX(1.6)
        timerSpriteLv:setScaleY(1.3)
        progressLb:setScaleY(0.8)
        loadingBarBg:setScaleY(1.3)

        local colorTb={G_ColorEquipPurple,G_ColorEquipGreen,G_ColorEquipBlue,G_ColorWhite}
        local stateLb = GetTTFLabelWrap(getlocal("ac_cpem_state"..vo.bosstype),G_getLS(25,20),CCSizeMake(self.bkgW-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        stateLb:setAnchorPoint(ccp(0.5,0.5))
        stateLb:setColor(colorTb[vo.bosstype])
        stateLb:setPosition(self.bkgW*0.5,numLb:getPositionY()-105)
        cell:addChild(stateLb)
    end

    local function initAttBtn(sy)
        local btnW=80
        local midW=35
        local colorTb={G_ColorEquipPurple,G_ColorEquipGreen,G_ColorEquipBlue,G_ColorEquipOrange}
        for ii=1,4 do
            local sx=(self.bkgW-(btnW+midW)*4)*0.5+(btnW+midW)*(ii-1)+(btnW+midW)*0.5
            local itemNum=vo["cpem_a"..ii]

            local function attFun(tag,object)
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.cpem then
                        acCpemVoApi:updata(sData.data.cpem)
                        FormatItem2(sData.data.cpem.reward,true,true)
                        self:update()
                    end
                end
                socketHelper:cpem_attack("cpem_a"..tag,itemNum,realSwitchSubTab)
            end
            local name,pic=getItem("cpem_a"..ii,"cpem")
            local attItem=GetButtonItem(pic,pic,pic,attFun,ii)
            attItem:setAnchorPoint(ccp(0.5,0))
            attItem:setScale(0.8)
            local attBtn = CCMenu:createWithItem(attItem)
            attBtn:setPosition(sx,sy)
            attBtn:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(attBtn)

            if itemNum<1 then
                attItem:setEnabled(false)
            end

            local attLb = GetTTFLabelWrap(getlocal("ac_cpem_att_name"..ii),G_getLS(22,18),CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            attLb:setAnchorPoint(ccp(0.5,0.5))
            attLb:setPosition(sx,sy+btnW+30)
            cell:addChild(attLb)
            attLb:setColor(colorTb[ii])

            local numLb = GetTTFLabel("x"..itemNum,22)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(sx+btnW*0.5-5,sy+5)
            cell:addChild(numLb)
        end

        local descLb = GetTTFLabelWrap(getlocal("ac_cpem_lab12"),G_getLS(25,20),CCSizeMake(self.bkgW-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0.5,1))
        descLb:setPosition(self.bkgW*0.5,sy-10)
        cell:addChild(descLb)

        local stateLb = GetTTFLabelWrap(getlocal("ac_cpem_lab13"),G_getLS(25,20),CCSizeMake(self.bkgW-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        stateLb:setAnchorPoint(ccp(0.5,1))
        stateLb:setColor(ccc3(227,139,105))
        stateLb:setPosition(self.bkgW*0.5,descLb:getPositionY()-descLb:getContentSize().height-10)
        cell:addChild(stateLb)
    end

    local function initRankInfo()
        local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_cpem_bkg2.png",CCRect(25, 25, 5, 5),function () end)
        bkg:setContentSize(CCSizeMake(self.bkgW-20, 120))
        bkg:setAnchorPoint(ccp(0, 0))
        bkg:setPosition(10,5)
        cell:addChild(bkg)

        local descLb = GetTTFLabelWrap(getlocal("ac_cpem_lab11",{vo.pdamage}),G_getLS(25,20),CCSizeMake(190,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0.5,0.5))
        descLb:setPosition(135,bkg:getContentSize().height*0.5)
        bkg:addChild(descLb)

        local descLb2 = GetTTFLabelWrap(getlocal("ac_cpem_lab1",{vo.adamage}),G_getLS(25,20),CCSizeMake(190,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        descLb2:setAnchorPoint(ccp(0.5,0.5))
        descLb2:setPosition(descLb:getPositionX()+215,descLb:getPositionY())
        bkg:addChild(descLb2)

        local function rankFun(tag,object)
            local dialog=acCpemRankDialog:new()
            dialog:show(self.bgLayer,self.layerNum+1)
        end
        local rankItem=GetButtonItem("ac_cpem_rank1.png","ac_cpem_rank2.png","ac_cpem_rank2.png",rankFun,ii)
        rankItem:setAnchorPoint(ccp(1,0.5))
        local rankMenu = CCMenu:createWithItem(rankItem)
        rankMenu:setPosition(bkg:getContentSize().width-10,bkg:getContentSize().height*0.5)
        rankMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        bkg:addChild(rankMenu)
    end

    initBossInfo(self.tvH-5)
    initAttBtn(220)
    initRankInfo()
end

function acCpemDialog:showTab2_cell5(cell,cfg,info)
    local vo=acCpemVoApi:getAcVo()

    local cellBkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_cpem_bkg2.png",CCRect(25, 25, 5, 5),function () end)
    cellBkg:setContentSize(CCSizeMake(self.bkgW-20, 145))
    cellBkg:setAnchorPoint(ccp(0, 0))
    cellBkg:setPosition(10,5)
    cell:addChild(cellBkg)

    -- local titleBkg = LuaCCSprite:createWithSpriteFrameName("acxscz_t5.png",function()end)
    -- titleBkg:setAnchorPoint(ccp(0,1))
    -- titleBkg:setPosition(0,cellBkg:getContentSize().height-5)
    -- cellBkg:addChild(titleBkg)

    local titleLb = GetTTFLabelWrap(getlocal("ac_cpem_tab2_task5",{cfg.num}),G_getLS(22,18),CCSizeMake(560,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(20,cellBkg:getContentSize().height-25)
    titleLb:setColor(ccc3(101,227,254))
    cell:addChild(titleLb)

    -- local iconGold=CCSprite:createWithSpriteFrameName("IconGold.png")
    -- iconGold:setAnchorPoint(ccp(0,0.5))
    -- iconGold:setPosition(titleLb:getPositionX()+titleLb:getContentSize().width+5,titleLb:getPositionY())
    -- titleBkg:addChild(iconGold)

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end

    local iconW=80
    local rdTb=FormatItem(cfg.r)
    for k1,v1 in pairs(rdTb) do
        local icon, iconScale = G_getItemIcon(v1, iconW, true, self.layerNum, checkTvScroll)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(10+(iconW+5)*(k1-1),10)
        cellBkg:addChild(icon)
        
        local numLabel = GetTTFLabel("x"..FormatNumber(v1.num), 20/iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width-10, 5)
        icon:addChild(numLabel)
    end

    local function drawFun(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.cpem then
                acCpemVoApi:updata(sData.data.cpem)
                FormatItem2(sData.data.cpem.reward,true,true)
                local costNum=tonumber(cfg.num)
                playerVoApi:setGems(playerVoApi:getGems()-costNum)
                self:update()
            end
        end

        local function buyGems()
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end
        if checkTvScroll()==true then
            local function buyFun()
                local costNum=tonumber(cfg.num)
                if playerVo.gems<costNum then
                    local num=costNum-playerVo.gems
                    local smallD=smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{costNum,playerVo.gems,num}),nil,self.layerNum+1)
                else
                    socketHelper:cpem_buygift(realSwitchSubTab)
                end
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyFun,getlocal("dialog_title_prompt"),getlocal("ac_lighttower_tab2_buy_tip",{cfg.num}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        end
    end
    local buyItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",drawFun,1,getlocal("buy"),25)
    buyItem:setScale(0.8)
    buyItem:setAnchorPoint(ccp(1,0))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(self.bkgW-50,15)
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    cellBkg:addChild(buyBtn)

    if info[2]>=info[3] then
        buyItem:setEnabled(false)
    end

    local proLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{info[3]-info[2],info[3]}),25)
    proLb:setAnchorPoint(ccp(0.5,0))
    proLb:setPosition(self.bkgW-110,75)
    cellBkg:addChild(proLb)

    return cell
end

function acCpemDialog:showTab2(cell)
    local descLb = GetTTFLabelWrap(getlocal("ac_cpem_lab14"),G_getLS(22,18),CCSizeMake(560,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(self.bkgW*0.5,self.tvH-30)
    descLb:setColor(ccc3(227,139,105))
    cell:addChild(descLb)

    local function callBack(...)
      return self:tab2Tv(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv2=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bkgW,self.tvH-60),nil)
    tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv2:setMaxDisToBottomOrTop(120)
    tv2:setAnchorPoint(ccp(0,0))
    tv2:setPosition(ccp(0,0))
    cell:addChild(tv2)
end

function acCpemDialog:tab2Tv(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    local vo=acCpemVoApi:getAcVo()
    return SizeOfTable(vo.taskList or {})
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.bkgW,160)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acCpemVoApi:getAcVo()
    local cellH=160
    local cfg=vo.taskList[idx+1]
    local info=vo.tk[idx+1]
    local iconStrTb={"icon_supply_lines.png","taskTab3_fb.png","taskTab3_zbts.png","taskTab3_cjzb.png","acSjb_box.png"}
    local curNum=FormatNumber(info[1])
    local maxNum=FormatNumber(cfg.num)
    local curDrawNum=info[2]
    local maxDrawNum=info[3]

    if idx==4 then
        return self:showTab2_cell5(cell,cfg,info)
    end

    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_cpem_bkg2.png",CCRect(25, 25, 5, 5),function () end)
    bkg:setContentSize(CCSizeMake(self.bkgW, cellH-10))
    bkg:setOpacity(0)
    bkg:setAnchorPoint(ccp(0.5,0))
    bkg:setPosition(ccp(self.bkgW*0.5,5))
    cell:addChild(bkg)

    local bkg2=LuaCCScale9Sprite:createWithSpriteFrameName("ac_cpem_bkg2.png",CCRect(25, 25, 5, 5),function () end)
    bkg2:setContentSize(CCSizeMake(self.bkgW-20, cellH-10))
    bkg2:setAnchorPoint(ccp(0.5,0))
    bkg2:setPosition(ccp(self.bkgW*0.5,0))
    bkg:addChild(bkg2)

    local iconSp = LuaCCSprite:createWithSpriteFrameName(iconStrTb[idx+1],function()end)
    iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
    iconSp:setAnchorPoint(ccp(0,0.5))
    iconSp:setPosition(ccp(20,cellH*0.5-5))
    bkg:addChild(iconSp,2)

    local paramTb={}
    if idx==0 then
        if curDrawNum==maxDrawNum then
            curNum=maxNum
        end
        paramTb={curNum,maxNum}
    else
        paramTb={maxNum}
    end
    local titleLb=GetTTFLabelWrap(getlocal("ac_cpem_tab2_task"..(idx+1),paramTb),G_getLS(22,16),CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(ccp(135,cellH*0.5))
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setColor(ccc3(101,227,254))
    bkg:addChild(titleLb)

    local getLb=GetTTFLabel(getlocal("ac_oneshot_lb1",{curDrawNum,maxDrawNum}),G_getLS(20,16))
    getLb:setAnchorPoint(ccp(0.5,0))
    getLb:setPosition(bkg:getContentSize().width-100,cellH*0.5+15)
    bkg:addChild(getLb)

    local function gotoFun()
        if cfg.type=="cj" then
            G_goToDialog("pp",self.layerNum+1,true)
        elseif cfg.type=="fa" or cfg.type=="fs" then
            G_goToDialog("fa",self.layerNum+1,true)
        elseif cfg.type=="cn" then
            G_goToDialog("cn",self.layerNum+1,true)
        end
    end

    local buyItem2=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",gotoFun,1,getlocal("ac_lighttower_tab1_btn2"),25)
    buyItem2:setScale(0.85)
    buyItem2:setAnchorPoint(ccp(0.5,1))
    local buyBtn2 = CCMenu:createWithItem(buyItem2)
    buyBtn2:setPosition(bkg:getContentSize().width-100,cellH*0.5+10)
    buyBtn2:setTouchPriority(-(self.layerNum-1)*20-2)
    bkg:addChild(buyBtn2)

    if curDrawNum==maxDrawNum then
        buyItem2:setEnabled(false)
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

function acCpemDialog:showTab3(cell)
    self.tickNum=0
    local contentH=180
    local function callBack(...)
      return self:tab3Tv(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv3=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bkgW,self.tvH-contentH),nil)
    tv3:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv3:setMaxDisToBottomOrTop(120)
    tv3:setAnchorPoint(ccp(0,0))
    tv3:setPosition(ccp(0,contentH))
    cell:addChild(tv3)

    local vo=acCpemVoApi:getAcVo()

    local bkgW=self.bkgW-20
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_cpem_bkg2.png",CCRect(25, 25, 5, 5),function () end)
    backSprie:setContentSize(CCSizeMake(bkgW,contentH))
    backSprie:setPosition(ccp(self.bkgW*0.5,5))
    backSprie:setAnchorPoint(ccp(0.5,0))
    cell:addChild(backSprie)

    local timeStr=activityVoApi:getActivityTimeStr(vo.acEt-24*3600,vo.acEt)
    local timeTime = GetTTFLabel(getlocal("ac_jtzg_lab4")..":"..timeStr,G_getLS(22,18))
    timeTime:setAnchorPoint(ccp(0,1))
    timeTime:setPosition(ccp(10, contentH-10))
    backSprie:addChild(timeTime)

    local desLabel,xxlb = G_LabelTableView(CCSizeMake(self.bkgW-40,50),getlocal("ac_cpem_lab3_desc"),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(50)
    desLabel:setAnchorPoint(ccp(0,1))
    desLabel:setPosition(ccp(10, contentH-90))
    backSprie:addChild(desLabel,5)
    xxlb:setColor(ccc3(227,139,105))

    ------------------------

    local fontSize=G_getLS(20,16)
    local rankLb=GetTTFLabelWrap(getlocal("activity_fqdzz_rank",{vo.currank or getlocal("dimensionalWar_out_of_rank")}),fontSize,CCSizeMake(220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    rankLb:setAnchorPoint(ccp(0,0.5))
    rankLb:setPosition(10,60)
    backSprie:addChild(rankLb)

    local statLb=GetTTFLabel("",fontSize,CCSizeMake(220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    statLb:setAnchorPoint(ccp(0,.5))
    statLb:setColor(G_ColorRed)
    statLb:setPosition(rankLb:getPositionX(),rankLb:getPositionY())
    backSprie:addChild(statLb)

    local curJFLb=GetTTFLabelWrap(getlocal("ac_cpem_lab1",{vo.damage or 0}),fontSize,CCSizeMake(220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    curJFLb:setAnchorPoint(ccp(0, 0))
    curJFLb:setColor(ccc3(101,227,254))
    curJFLb:setPosition(ccp(rankLb:getPositionX(),10))
    backSprie:addChild(curJFLb)

    local function refreshFun(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data and sData.data.cpem then
                acCpemVoApi:updata(sData.data.cpem)
                self:update()
            end
        end
        self.tickNum=0
        socketHelper:cpem_rankingList(realSwitchSubTab)
    end

    local refreshItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",refreshFun,1,getlocal("activity_nationalDay_tab1_centerBtnLab"),25)
    refreshItem:setScale(0.8)
    self.refreshItem=refreshItem
    refreshItem:setAnchorPoint(ccp(0,0))
    local refreshMenu = CCMenu:createWithItem(refreshItem)
    refreshMenu:setPosition(300,10)
    refreshMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    backSprie:addChild(refreshMenu)

    local function drawFun(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data and sData.data.cpem then
                if vo.r==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_cpem_lab5"),30)
                end
                acCpemVoApi:updata(sData.data.cpem)
                FormatItem2(sData.data.cpem.reward,true,true)
                self:update()
            end
        end
        socketHelper:cpem_rankingReward(vo.currank,realSwitchSubTab)
    end

    local drawItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",drawFun,1,getlocal("ac_anniversary2_btn_get"),25)
    drawItem:setScale(0.8)
    drawItem:setAnchorPoint(ccp(0,0))
    local drawMenu = CCMenu:createWithItem(drawItem)
    drawMenu:setPosition(440,10)
    drawMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    backSprie:addChild(drawMenu)

    local drawLb=GetTTFLabel(getlocal("ac_redbagback_lb3",{vo.rt,vo.rGetLimit}),fontSize)
    drawLb:setAnchorPoint(ccp(0.5,0))
    drawLb:setPosition(505,70)
    backSprie:addChild(drawLb)

    rankLb:setVisible(false)
    local tipStr=""
    if playerVoApi:getPlayerAid()==0 then
        tipStr="ac_allianceshare_lab5"
        drawItem:setEnabled(false)
        refreshItem:setEnabled(false)
    elseif acCpemVoApi:isOver()==false then
        tipStr="ac_Hfdz_task_tab2_lb7"
        drawItem:setEnabled(false)
        refreshItem:setEnabled(false)
    elseif vo.damage<vo.rLimit or vo.currank<vo.rNumLimit then
        tipStr="dimensionalWar_out_of_rank"
        drawItem:setEnabled(false)
    elseif vo.rt>=vo.rGetLimit and vo.pr==1 then
        tipStr="ac_jtzg_lab13"
        drawItem:setEnabled(false)
    elseif vo.r==1 then
        tipStr="ac_anniversary2_btn_got"
        drawItem:setEnabled(false)
    else
        statLb:setVisible(false)
        rankLb:setVisible(true)
    end
    statLb:setString(getlocal(tipStr))
end

function acCpemDialog:tab3Tv(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    local vo=acCpemVoApi:getAcVo()
    return SizeOfTable(vo.rankingList or {})
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.bkgW,160)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local cH=150
    local backSprie=CCSprite:createWithSpriteFrameName("ac_cpem_cell_bkg.png")
    backSprie:setPosition(ccp(20,0))
    backSprie:setAnchorPoint(ccp(0,0))
    cell:addChild(backSprie)

    local cmSize=G_getLS(22,18)
    local vo=acCpemVoApi:getAcVo()
    local cfg=vo.rankingList[idx+1]
    local bkgW=backSprie:getContentSize().width

    if (idx+1)<=3 then
        local titleBkg2 = CCSprite:createWithSpriteFrameName("top"..(idx+1)..".png")
        titleBkg2:setAnchorPoint(ccp(0, 1))
        titleBkg2:setPosition(ccp(-5, backSprie:getContentSize().height+20))
        backSprie:addChild(titleBkg2)
    else
        local rankLb=GetTTFLabel(idx+1,cmSize)
        rankLb:setAnchorPoint(ccp(0.5, 1))
        rankLb:setPosition(ccp(30, cH-2))
        backSprie:addChild(rankLb)
    end

    local nameLb=GetTTFLabel(cfg[4]..getlocal("ac_zjdz_lab5",{cfg[1]}),cmSize)
    nameLb:setAnchorPoint(ccp(0.5, 1))
    nameLb:setPosition(ccp(bkgW*0.3, cH-2))
    backSprie:addChild(nameLb)

    local jifenLb=GetTTFLabel(getlocal("ac_cpem_lab1",{cfg[3]}),cmSize)
    jifenLb:setAnchorPoint(ccp(0.5, 1))
    jifenLb:setPosition(ccp(bkgW*0.75, nameLb:getPositionY()))
    backSprie:addChild(jifenLb)

    local rdLb=GetTTFLabel(getlocal("ac_cpem_lab3"),cmSize-2)
    rdLb:setAnchorPoint(ccp(0, 0.5))
    rdLb:setPosition(ccp(110, 90))
    rdLb:setColor(ccc3(101,227,254))
    backSprie:addChild(rdLb)

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    local iconW=50
    local rd=self:getRankRd(idx+1)
    local rdTb=FormatItem(rd,true,true)
    local totalW1=iconW*SizeOfTable(rdTb or 0)
    local sx1=(self.bkgW*0.5-totalW1)*0.5-10
    for k2,v2 in pairs(rdTb) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v2,iconW,true,self.layerNum,checkTvScroll)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      icon:setAnchorPoint(ccp(0,0))
      icon:setPosition(sx1+(k2-1)*(iconW+10),15)
      backSprie:addChild(icon)
      local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
      numLb:setAnchorPoint(ccp(1,0))
      numLb:setScale(1/iconScale*0.5)
      numLb:setPosition(icon:getContentSize().width-5,5)
      icon:addChild(numLb)
    end

    local rdLb2=GetTTFLabel(getlocal("ac_cpem_lab2"),cmSize-2)
    rdLb2:setAnchorPoint(ccp(0, 0.5))
    rdLb2:setPosition(ccp(400, rdLb:getPositionY()))
    rdLb2:setColor(ccc3(101,227,254))
    backSprie:addChild(rdLb2)

    local iconW=50
    local rd=self:getRankRd2(idx+1)
    local rdTb=FormatItem(rd,true,true)
    local totalW2=iconW*SizeOfTable(rdTb or 0)
    local sx2=(self.bkgW*0.5-totalW2)*0.5-20
    for k2,v2 in pairs(rdTb) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v2,iconW,true,self.layerNum,checkTvScroll)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      icon:setAnchorPoint(ccp(0,0))
      icon:setPosition(self.bkgW*0.5+sx2+(k2-1)*(iconW+10),15)
      backSprie:addChild(icon)
      local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
      numLb:setAnchorPoint(ccp(1,0))
      numLb:setScale(1/iconScale*0.5)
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

function acCpemDialog:getRankRewardStr()
    local vo=acCpemVoApi:getAcVo()
    local rewardStr = ""
    for k,v in pairs(vo.section) do
        local str
        local awardStr=""
        local rank1
        local rank2
        if v[1] and v[2]  then
            rank1 = v[1]
            rank2 = v[2]
        end
        local award = FormatItem(vo.rank[k])
        for k1,v1 in pairs(award) do
            local nameStr=v1.name
            if k1==SizeOfTable(award) then
                awardStr = awardStr..nameStr .. " x" .. v1.num
            else
                awardStr = awardStr..nameStr .. " x" .. v1.num .. ","
            end
        end
        awardStr=awardStr.."\n"..getlocal("ac_cpem_lab4")
        local award2 = FormatItem(vo.trank[k])
        for k2,v2 in pairs(award2) do
            local nameStr=v2.name
            if k2==SizeOfTable(award2) then
                awardStr = awardStr..nameStr .. " x" .. v2.num
            else
                awardStr = awardStr..nameStr .. " x" .. v2.num .. ","
            end
        end
        if rank1 == rank2 then
            str = getlocal("activity_cuikulaxiu_rankToReward",{rank1,awardStr})
        else
            str = getlocal("activity_cuikulaxiu_rankTorankReward",{rank1,rank2,awardStr})
        end
        rewardStr=rewardStr..str.."\n\n"
    end
    return rewardStr.."\n"
end

function acCpemDialog:getRankRd(rankNum)
    local vo=acCpemVoApi:getAcVo()
    for k,v in pairs(vo.section) do
        for i=v[1],v[2] do
            if i==rankNum then
                return vo.rank[k] or {}
            end
        end
    end
    return {}
end

function acCpemDialog:getRankRd2(rankNum)
    local vo=acCpemVoApi:getAcVo()
    for k,v in pairs(vo.section) do
        for i=v[1],v[2] do
            if i==rankNum then
                return vo.trank[k] or {}
            end
        end
    end
    return {}
end

function acCpemDialog:update()
    if self.tv then
        self.tv:reloadData()

        if acCpemVoApi:isOver()==true and self.selectedTabIndex~=2 then
            self.maskBkg:setPosition(ccp(0,0))
        else
            self.maskBkg:setPosition(ccp(9999,0))
        end
    end
end

function acCpemDialog:refreshUI()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.cpem then
            acCpemVoApi:updata(sData.data.cpem)
            self.tvLen=1 
            self:update()
        end
    end
    if self.selectedTabIndex==0 then
        socketHelper:cpem_boss(realSwitchSubTab)
    elseif self.selectedTabIndex==1 then
        socketHelper:cpem_task(realSwitchSubTab)
    elseif self.selectedTabIndex==2 then
        socketHelper:cpem_rankingList(realSwitchSubTab)
    end
end

function acCpemDialog:tick()
    local vo=acCpemVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    else
        if self.isToday~=acCpemVoApi:isToday() then
            self.isToday=acCpemVoApi:isToday()
            self:refreshUI()
        end

        if acCpemVoApi:isOver()==true and self.selectedTabIndex~=2 then
            self.maskBkg:setPosition(ccp(0,0))
        else
            self.maskBkg:setPosition(ccp(9999,0))
        end

        if self.selectedTabIndex==2 then
            if self.tickNum  and self.refreshItem then
                if acCpemVoApi:acIsStop()==false and acCpemVoApi:isOver()==false then
                    self.tickNum=self.tickNum+1
                    if self.tickNum>5 then
                        self.refreshItem:setEnabled(true)
                    else
                        self.refreshItem:setEnabled(false)
                    end
                else
                    self.refreshItem:setEnabled(false)
                end
            end
        end
    end
end

function acCpemDialog:dispose()
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acTopBkg.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/taskTab3Img.plist")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end





