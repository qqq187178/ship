acSyzsDialog=commonDialog:new()

function acSyzsDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end 

function acSyzsDialog:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.syzs then
            acSyzsVoApi:updata(sData.data.syzs)
            
            self:initTitle()
            self:updateUI()
        end
    end
    socketHelper:syzs_refresh(realSwitchSubTab)
end

function acSyzsDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo=acSyzsVoApi:getAcVo()

    local addH=G_is5x(60,20)
    local titleW = G_VisibleSizeWidth-10
    local titleH = 150+addH
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(50,40,1,1),function () end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titleH))
    backSprie:setPosition(ccp(5, G_VisibleSizeHeight-90))
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellow)
    timeTime:setPosition(ccp(titleW*0.5, titleH -10))
    backSprie:addChild(timeTime,3)
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titleH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,60+addH),getlocal("ac_syzs_desc"),22,kCCTextAlignmentLeft,G_ColorYellowPro)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-11)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_syzs_info5"),"\n",getlocal("ac_syzs_info4"),"\n",getlocal("ac_syzs_info3"),"\n",getlocal("ac_syzs_info2"),"\n",getlocal("ac_syzs_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_getLS(25,22),nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titleH - 35))
    backSprie:addChild(menuDesc,1)

    self.tvH=G_VisibleSizeHeight-255-addH
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,self.tvH),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(0,20)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    -- self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv)
end

function acSyzsDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,self.tvH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bkg1=CCSprite:create("public/ac_syzs_bkg1.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bkg1:setPosition(0,235)
    bkg1:setAnchorPoint(ccp(0,0))
    cell:addChild(bkg1)

    local addBkg
    if G_is5x(true,false)==true then
        addBkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_syzs_mask.png",CCRect(1,16,1,1),function () end)
        addBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,200))
        addBkg:setAnchorPoint(ccp(0,0))
        addBkg:setPosition(0,bkg1:getPositionY()+bkg1:getContentSize().height-32)
        cell:addChild(addBkg)
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bkg2=CCSprite:create("public/ac_syzs_bkg2.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bkg2:setPosition(G_VisibleSizeWidth*0.5,0)
    bkg2:setAnchorPoint(ccp(0.5,0))
    cell:addChild(bkg2)

    self:initTop(bkg1,addBkg)
    self:initBtn(bkg1)
    self:initBottom(bkg2)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acSyzsDialog:initTop(backSprie,addBkg)
    local vo=acSyzsVoApi:getAcVo()
    local cfg=vo.acCfg
    local fs=G_getLS(22,18)

    -- local particleS = CCParticleSystemQuad:create("public/lizi3.plist")
    -- particleS:setPositionType(kCCPositionTypeRelative)
    -- particleS:setPosition(200,160)
    -- particleS:setAnchorPoint(ccp(0,0))
    -- -- particleS:setAutoRemoveOnFinish(true) -- 自动移除
    -- backSprie:addChild(particleS,10)

    local function playEff(posTb)
        local effSp=CCSprite:createWithSpriteFrameName("ac_syzs_eff_a1.png")
        effSp:setAnchorPoint(ccp(0.5,0.5))
        effSp:setPosition(posTb)
        effSp:setAnchorPoint(ccp(0.5,0.5))
        effSp:setScale(2)
        backSprie:addChild(effSp,10)
        
        local pzArr=CCArray:create()
        for kk=1,10 do
            local nameStr="ac_syzs_eff_a"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.07)
        local animate=CCAnimate:create(animation)
        local seq = CCRepeatForever:create(animate)
        effSp:runAction(seq)
    end
    playEff(ccp(130,220))
    playEff(ccp(510,220))

    local descLb=GetTTFLabelWrap(getlocal("ac_syzs_lb7",{cfg.pool2[#cfg.pool2].cost}),fs,CCSizeMake(440,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0.5))
    descLb:setPosition(ccp(10,G_is5x(80,410)))
    descLb:setColor(G_ColorYellow)
    
    local function refreshFun()
        self:updateUI()
    end
    local function getHandler()
        local td = acSyzsBuyDialog:new()
        td:init(self.layerNum+1,refreshFun)
    end
    local getBtn=GetButtonItem("ac_syzs_plus1.png","ac_syzs_plus2.png","ac_syzs_plus1.png",getHandler,11,nil,nil)
    local getMenu=CCMenu:createWithItem(getBtn)
    getMenu:setAnchorPoint(ccp(1,1))
    getMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    getMenu:setPosition(G_VisibleSizeWidth-30,descLb:getPositionY())

    local hasIcon = CCSprite:createWithSpriteFrameName("ac_syzs_item.png")
    hasIcon:setScale(0.5)
    hasIcon:setAnchorPoint(ccp(0,0.5))
    hasIcon:setPosition(G_VisibleSizeWidth-180,descLb:getPositionY())

    local hasLb = GetTTFLabel(vo.syzs_a1, 25)
    hasLb:setAnchorPoint(ccp(0,0.5))
    hasLb:setPosition(hasIcon:getPositionX()+45,hasIcon:getPositionY())
    

    if G_is5x(true,false)==true then
        addBkg:addChild(descLb)
        addBkg:addChild(getMenu)
        addBkg:addChild(hasIcon)
        addBkg:addChild(hasLb)
    else
        backSprie:addChild(descLb)
        backSprie:addChild(getMenu)
        backSprie:addChild(hasIcon)
        backSprie:addChild(hasLb)
    end

    local descLbY=G_is5x(380,360)
    local xxMake=CCSizeMake(G_getLS(250,280), G_getLS(50,80))
    local leftBkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_syzs_img2.png",CCRect(119,25,1,1),function () end)
    backSprie:setContentSize(xxMake)
    leftBkg:setAnchorPoint(ccp(0,0.5))
    leftBkg:setPosition(25,descLbY)
    backSprie:addChild(leftBkg)

    local leftLb=GetTTFLabelWrap(getlocal("ac_syzs_lb4"),fs,CCSizeMake(leftBkg:getContentSize().width-6,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    leftLb:setAnchorPoint(ccp(0.5,0.5))
    leftLb:setPosition(leftBkg:getContentSize().width*0.5,leftBkg:getContentSize().height*0.5)
    leftBkg:addChild(leftLb)

    local rightBkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_syzs_img2.png",CCRect(119,25,1,1),function () end)
    backSprie:setContentSize(xxMake)
    rightBkg:setAnchorPoint(ccp(1,0.5))
    rightBkg:setPosition(G_VisibleSizeWidth-25,descLbY)
    backSprie:addChild(rightBkg)

    local rightLb=GetTTFLabelWrap(getlocal("ac_syzs_lb5"),fs,CCSizeMake(rightBkg:getContentSize().width-6,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rightLb:setAnchorPoint(ccp(0.5,0.5))
    rightLb:setPosition(rightBkg:getContentSize().width*0.5,rightBkg:getContentSize().height*0.5)
    rightBkg:addChild(rightLb)

    local function jhHandler()
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.syzs then
                acSyzsVoApi:updata(sData.data.syzs)
                self:updateUI()
            end
        end
        socketHelper:syzs_act(1,realSwitchSubTab)
    end
    -- local function qxHandler()
    --     local function realSwitchSubTab(fn, data)
    --         local ret, sData = base:checkServerData(data)
    --         if ret == true and sData.data.syzs then
    --             acSyzsVoApi:updata(sData.data.syzs)
    --             self:updateUI()
    --         end
    --     end
    --     socketHelper:syzs_act(0,realSwitchSubTab)
    -- end
    -- local btnx=320
    -- local btny=212
    -- local jhItem=GetButtonItem("ac_syzs_btn1.png","ac_syzs_btn1.png","ac_syzs_btn1.png",jhHandler,2,getlocal("ac_syzs_lb12"),G_getLS(22,16),32)
    -- jhItem:setAnchorPoint(ccp(0.5,0.5))
    -- local jhBtnLb=tolua.cast(jhItem:getChildByTag(32),"CCLabelTTF")
    -- jhBtnLb:setColor(ccc3(30,30,30))
    -- local jhMenu=CCMenu:createWithItem(jhItem);
    -- jhMenu:setTouchPriority(-(self.layerNum-1)*20-2);
    -- jhMenu:setPosition(btnx,btny)
    -- backSprie:addChild(jhMenu,2)

    -- local qxItem=GetButtonItem("ac_syzs_btn2.png","ac_syzs_btn2.png","ac_syzs_btn2.png",qxHandler,2,getlocal("cancel"),G_getLS(22,16),32)
    -- qxItem:setAnchorPoint(ccp(0.5,0.5))
    -- local qxBtnLb=tolua.cast(qxItem:getChildByTag(32),"CCLabelTTF")
    -- qxBtnLb:setColor(ccc3(30,30,30))
    -- local qxMenu=CCMenu:createWithItem(qxItem);
    -- qxMenu:setTouchPriority(-(self.layerNum-1)*20-2);
    -- qxMenu:setPosition(btnx,btny)
    -- backSprie:addChild(qxMenu,2)

    -- if vo.act==1 then
    --     jhItem:setPosition(9999,0)
    -- else
    --     qxItem:setPosition(9999,0)
    -- end

end

function acSyzsDialog:initBtn(cell)
    local vo=acSyzsVoApi:getAcVo()
    local cfg=vo.acCfg
    local function btnClick(tag,object)
        local cost
        if tag==1 then
            cost=cfg.diamond1
        else
            cost=cfg.diamond2
            if cost>playerVoApi:getGems() then
                GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost,nil)
                return
            end
        end
        

        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.syzs then
                    acSyzsVoApi:updata(sData.data.syzs)
                end
                
                if tag==2 then
                    local playerGem=playerVoApi:getGems()
                    playerVoApi:setGems(playerGem-cost)
                end

                G_dadian2("ac_syzs_"..tag,1)

                self:updateUI()
            end
        end

        socketHelper:syzs_lottery(tag,getRawardCallback)
    end

    local cost1,cost2=cfg.diamond1,cfg.diamond2
    local goldIconAddH=18
    local btnY=10
    local getTb=acSyzsVoApi:getRetrunTb()
    local btnItem1=GetButtonItem("ac_common_btn1.png","ac_common_btn2.png","ac_common_btn1.png",btnClick,1,getlocal("ac_syzs_lb8"),G_getLS(25,20))
    btnItem1:setAnchorPoint(ccp(0.5,0))
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(120,btnY)
    cell:addChild(btn1)

    local leftBkg = CCSprite:createWithSpriteFrameName("ac_syzs_img.png")
    leftBkg:setAnchorPoint(ccp(0.5,0.5))
    leftBkg:setPosition(btnItem1:getContentSize().width/2,btnItem1:getContentSize().height+goldIconAddH)
    btnItem1:addChild(leftBkg)

    local goldIcon1 = CCSprite:createWithSpriteFrameName("ac_syzs_item.png")
    goldIcon1:setAnchorPoint(ccp(0.5,0.5))
    goldIcon1:setScale(0.3)
    goldIcon1:setPosition(30,leftBkg:getContentSize().height*0.5)
    leftBkg:addChild(goldIcon1)

    local costLb1 = GetTTFLabel(cost1, 25)
    costLb1:setAnchorPoint(ccp(0,0.5))
    costLb1:setPosition(50,goldIcon1:getPositionY())
    leftBkg:addChild(costLb1)

    local getGoldLb = GetTTFLabel(getTb[1], 25)
    getGoldLb:setAnchorPoint(ccp(1,0.5))
    getGoldLb:setPosition(140,218)
    cell:addChild(getGoldLb)

    local btnItem2=GetButtonItem("ac_common_btn3.png","ac_common_btn4.png","ac_common_btn3.png",btnClick,2,getlocal("ac_syzs_lb9"),G_getLS(25,20))
    btnItem2:setAnchorPoint(ccp(0.5,0))
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-4);
    btn2:setPosition(520,btnY)
    cell:addChild(btn2)

    local rightBkg = CCSprite:createWithSpriteFrameName("ac_syzs_img.png")
    rightBkg:setAnchorPoint(ccp(0.5,0.5))
    rightBkg:setPosition(btnItem2:getContentSize().width/2,btnItem2:getContentSize().height+goldIconAddH)
    btnItem2:addChild(rightBkg)

    local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon2:setAnchorPoint(ccp(0,0.5))
    goldIcon2:setPosition(5,rightBkg:getContentSize().height*0.5)
    rightBkg:addChild(goldIcon2)

    local costLb2 = GetTTFLabel(cost2, 25)
    costLb2:setAnchorPoint(ccp(0,0.5))
    costLb2:setPosition(50,goldIcon2:getPositionY())
    rightBkg:addChild(costLb2)

    local getGoldLb2 = GetTTFLabel(getlocal("ac_ghost_lb3",{getTb[2]*100}), 25)
    getGoldLb2:setAnchorPoint(ccp(0.5,0.5))
    getGoldLb2:setPosition(518,getGoldLb:getPositionY()+2)
    cell:addChild(getGoldLb2)

    -- if vo.act==1 then
    --     btnItem1:setEnabled(false)
    --     btnItem2:setEnabled(false)
    if vo.syzs_a1<cfg.diamond1 then
        btnItem1:setEnabled(false)
    elseif playerVoApi:getGems()<cfg.diamond2 then
        costLb2:setColor(G_ColorRed)
    end
end

function acSyzsDialog:initBottom(backSprie)
    local vo=acSyzsVoApi:getAcVo()
    local cfg=vo.acCfg

    local titleBkg2 = CCSprite:createWithSpriteFrameName("achdwy_tbkg2.png");
    titleBkg2:setAnchorPoint(ccp(0,0))
    titleBkg2:setScaleX(640/titleBkg2:getContentSize().width)
    titleBkg2:setPosition(10,190)
    backSprie:addChild(titleBkg2)

    local getNumLb = GetBMLabel(vo.canget,G_GoldFontSrc2)
    -- getNumLb:setScale(0.6)
    getNumLb:setAnchorPoint(ccp(0,0.5))
    getNumLb:setPosition(230,120)
    backSprie:addChild(getNumLb)

    local titleLb2 = GetTTFLabel(getlocal("ac_syzs_lb11"),G_getLS(22,16))
    titleLb2:setAnchorPoint(ccp(0.5,0.5))
    titleLb2:setPosition(titleBkg2:getContentSize().width*0.5,titleBkg2:getContentSize().height*0.5)
    titleBkg2:addChild(titleLb2)    

    local function logHandler()
        self:recordHandler()
    end
    local logBtn=GetButtonItem("ac_common_log2.png","ac_common_log2.png","ac_common_log2.png",logHandler,11,nil,nil)
    local logMenu=CCMenu:createWithItem(logBtn)
    logMenu:setAnchorPoint(ccp(1,1))
    logMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    logMenu:setPosition(G_VisibleSizeWidth-50,160)
    backSprie:addChild(logMenu)
    -- local getLb=GetTTFLabelWrap(getlocal("ac_syzs_lb1"),G_getLS(22,18),CCSize(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- getLb:setAnchorPoint(ccp(0.5,1))
    -- getLb:setPosition(getBtn:getContentSize().width*getBtn:getScale()*0.5,8)
    -- getLb:setScale(1/getBtn:getScale())
    -- getBtn:addChild(getLb)

    local function callBack( ... )
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.syzs then
                acSyzsVoApi:updata(sData.data.syzs)
                
                FormatItem2(sData.data.syzs.reward,true,true)
                self:updateUI()
                G_dadian2("ac_syzs_lq",1)
            end
        end
        socketHelper:syzs_gems(realSwitchSubTab)
    end
    local drawItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",callBack,nil,getlocal("ac_anniversary2_btn_get"),25,11)
    drawItem:setAnchorPoint(ccp(1,0))
    local drawMenu=CCMenu:createWithItem(drawItem)
    drawMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    drawMenu:setPosition(G_VisibleSizeWidth-20,30)
    backSprie:addChild(drawMenu)

    if vo.canget<1 then
        drawItem:setEnabled(false)
    end

    local descLb=GetTTFLabelWrap(getlocal("ac_syzs_lb10",{vo.received,cfg.getMax}),G_getLS(22,18),CCSizeMake(560,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0.5))
    descLb:setPosition(10,15)
    -- descLb:setColor(G_ColorYellow)
    backSprie:addChild(descLb)
end

function acSyzsDialog:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.report and #sData.data.report==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
                do return end
            end

            local record={}
            if sData.data.report then
                for k,v in pairs(sData.data.report) do
                  
                  local desc=getlocal("ac_Gqlh_reward_title")
                  local reward={}
                  table.insert(reward,FormatItem({u={{gems=v[2]}}})[1] )
                 
                  local colorTb={nil,G_ColorYellowPro,nil}
                  table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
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
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
                do return end
            end
            local function confirmHandler()
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("ac_Gqlh_log"),record,false,self.layerNum+1,confirmHandler,true,10)
        end
    end
    socketHelper:syzs_log(callback)
end

function acSyzsDialog:updateUI()
    local vo = acSyzsVoApi:getAcVo()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acSyzsDialog:dispose()
    
end
