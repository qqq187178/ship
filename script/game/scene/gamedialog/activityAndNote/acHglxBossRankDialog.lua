acHglxBossRankDialog ={}
function acHglxBossRankDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acHglxBossRankDialog:show(bgLayer,layerNum)
    self.bgLayer=bgLayer
    self.layerNum=layerNum
    local function getRawardCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hglx then
            acHglxVoApi:updateData(sData.data.hglx)
            self.rank=sData.data.hglx.rank
            self:init()
        end
    end
    socketHelper:hglx_rank(4,getRawardCallback)
end

function acHglxBossRankDialog:init()
    local vo=acHglxVoApi:getAcVo()
    local function touchFun()
        self:close()
    end
    local maskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),touchFun)
    maskBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    maskBkg:setAnchorPoint(ccp(0,0))
    maskBkg:setOpacity(200)
    self.bgLayer:addChild(maskBkg,20)
    maskBkg:setTouchPriority(-(self.layerNum-1)*20-23)
    maskBkg:setIsSallow(true)
    self.maskBkg=maskBkg

    self.bkgW=600
    local bkgH=820
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acAnniversary3_big_bg.png",CCRect(304, 80,2,1),function () end)
    backSprie:setAnchorPoint(ccp(0.5,0.5))
    backSprie:setContentSize(CCSizeMake(self.bkgW, bkgH))
    backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-25)
    self.bgLayer:addChild(backSprie,20)
    self.bkg=backSprie

    local function cfun()
        self:close()
    end
    local cBtnItem=GetButtonItem("acAnniversary3_exit1.png","acAnniversary3_exit2.png","acAnniversary3_exit2.png",cfun)
    cBtnItem:setAnchorPoint(ccp(1,1))
    local cBtn = CCMenu:createWithItem(cBtnItem)
    cBtn:setPosition(self.bkgW-35,bkgH-5)
    cBtn:setTouchPriority(-(self.layerNum-1)*20-26)
    backSprie:addChild(cBtn,2)

    local tlb = GetTTFLabel(getlocal("ac_hglx_lb34"),G_getLS(G_mainTitleSize,20))
    tlb:setAnchorPoint(ccp(0.5,1))
    tlb:setPosition(ccp(self.bkgW*0.5,bkgH-15))
    self.bkg:addChild(tlb)

    local sy=bkgH-80-135
    self.cellLen=SizeOfTable(self.rank)
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,sy),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-30)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,135))
    self.tv:setMaxDisToBottomOrTop(120)
    backSprie:addChild(self.tv)

    self:initOther()
end

function acHglxBossRankDialog:initOther()
    local vo=acHglxVoApi:getAcVo()
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_cpem_bkg2.png",CCRect(25, 25, 5, 5),function () end)
    backSprie:setContentSize(CCSizeMake(self.bkgW-10,120))
    backSprie:setPosition(ccp(self.bkgW*0.5,5))
    backSprie:setAnchorPoint(ccp(0.5,0))
    self.bkg:addChild(backSprie)

    local fontSize=G_getLS(20,16)
    -- local rankLb=GetTTFLabelWrap(getlocal("activity_fqdzz_rank",{vo.currank or getlocal("dimensionalWar_out_of_rank")}),fontSize,CCSizeMake(220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    -- rankLb:setAnchorPoint(ccp(0,0.5))
    -- rankLb:setPosition(10,60)
    -- backSprie:addChild(rankLb)

    -- local statLb=GetTTFLabel("",fontSize,CCSizeMake(220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    -- statLb:setAnchorPoint(ccp(0,.5))
    -- statLb:setColor(G_ColorRed)
    -- statLb:setPosition(rankLb:getPositionX(),rankLb:getPositionY())
    -- backSprie:addChild(statLb)

    -- local curJFLb=GetTTFLabelWrap(getlocal("ac_cpem_lab1",{vo.damage or 0}),fontSize,CCSizeMake(220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    -- curJFLb:setAnchorPoint(ccp(0, 0))
    -- curJFLb:setColor(ccc3(101,227,254))
    -- curJFLb:setPosition(ccp(rankLb:getPositionX(),10))
    -- backSprie:addChild(curJFLb)

    -- local function drawFun(tag,object)
    --     local function realSwitchSubTab(fn,data)
    --         local ret,sData=base:checkServerData(data)
    --         if ret==true and sData.data.hglx then
    --             acHglxVoApi:updateData(sData.data.hglx)
    --             FormatItem2(sData.data.hglx.reward,true,true)
    --             self.drawItem:setEnnabled(false)
    --             self.drawLb:setString(getlocal("ac_redbagback_lb3",{vo.bb[2],1}))
    --         end
    --     end
    --     socketHelper:hglx_rankreward(4, realSwitchSubTab)
    -- end

    -- local drawItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",drawFun,1,getlocal("ac_anniversary2_btn_get"),25)
    -- drawItem:setScale(0.8)
    -- drawItem:setAnchorPoint(ccp(0,0))
    -- self.drawItem=drawItem
    -- local drawMenu = CCMenu:createWithItem(drawItem)
    -- drawMenu:setPosition(440,10)
    -- drawMenu:setTouchPriority(-(self.layerNum-1)*20-26)

    -- local drawLb=GetTTFLabel(getlocal("ac_redbagback_lb3",{vo.bb[2],1}),fontSize)
    -- drawLb:setAnchorPoint(ccp(0.5,0))
    -- drawLb:setPosition(505,70)
    -- self.drawLb=drawLb

    -- if vo.bb[1]==1 then
    --     backSprie:addChild(drawMenu)
    --     backSprie:addChild(drawLb)

    --     if vo.bb[2]==1 then
    --         drawItem:setEnabled(false)
    --     end
    -- end

    -- rankLb:setVisible(false)
    -- local tipStr=""
    -- if vo.bb[1]==0 then
    --     tipStr="dimensionalWar_out_of_rank"
    --     drawItem:setEnabled(false)
    -- elseif vo.bb[2]==1 then
    --     tipStr="ac_anniversary2_btn_got"
    --     drawItem:setEnabled(false)
    -- else
    --     statLb:setVisible(false)
    --     rankLb:setVisible(true)
    -- end
    -- statLb:setString(getlocal(tipStr))
end

function acHglxBossRankDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,135)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local cH=120
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_hglx_img2.png",CCRect(125, 16, 5, 5),function () end)
    backSprie:setContentSize(CCSizeMake(self.bkgW-20, cH))
    backSprie:setAnchorPoint(ccp(0, 0))
    backSprie:setPosition(10,5)
    cell:addChild(backSprie)

    local titleBkg = CCSprite:createWithSpriteFrameName("ac_hglx_img3.png")
    titleBkg:setAnchorPoint(ccp(0, 1))
    titleBkg:setPosition(0,cH)
    backSprie:addChild(titleBkg)

    local cmSize=G_getLS(22,18)
    local vo=acHglxVoApi:getAcVo()
    local cfg=vo.acCfg
    local info=self.rank[idx+1]
    local serverName=info[1]
    local jfNum=info[2]
    local bkgW=backSprie:getContentSize().width

    if (idx+1)<=3 then
        local titleBkg2 = CCSprite:createWithSpriteFrameName("top"..(idx+1)..".png")
        titleBkg2:setAnchorPoint(ccp(0.5, 0.5))
        titleBkg2:setPosition(30, titleBkg:getContentSize().height*0.5)
        titleBkg:addChild(titleBkg2)
    else
        local rankLb=GetTTFLabel(idx+1,25)
        rankLb:setAnchorPoint(ccp(0.5, 0.5))
        rankLb:setPosition(30, titleBkg:getContentSize().height*0.5)
        titleBkg:addChild(rankLb)
    end

    local nameLb=GetTTFLabel(getlocal("ac_hglx_lb9",{serverName}),cmSize)
    nameLb:setAnchorPoint(ccp(0.5, 1))
    nameLb:setPosition(ccp(bkgW*0.3, cH-2))
    backSprie:addChild(nameLb)

    local jifenLb=GetTTFLabel(getlocal("ac_hglx_lb10",{jfNum}),cmSize)
    jifenLb:setAnchorPoint(ccp(0.5, 1))
    jifenLb:setPosition(ccp(bkgW*0.75, nameLb:getPositionY()))
    backSprie:addChild(jifenLb)

    local rdLb=GetTTFLabel(getlocal("ac_hglx_lb11"),cmSize-2)
    rdLb:setAnchorPoint(ccp(0, 0.5))
    rdLb:setPosition(20,35)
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
    local rd=cfg.rankList1[idx+1] and cfg.rankList1[idx+1].r or cfg.rankList1[5].r
    local rdTb=FormatItem(rd,true,true)
    local sx=rdLb:getPositionX()+rdLb:getContentSize().width+5
    for k2,v2 in pairs(rdTb) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v2,iconW,true,self.layerNum+1,checkTvScroll)
      icon:setTouchPriority(-(self.layerNum-1)*20-26)
      icon:setAnchorPoint(ccp(0,0.5))
      icon:setPosition(sx+(k2-1)*(iconW+10),35)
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

function acHglxBossRankDialog:close()
    if self.bkg then
        self.bkg:removeFromParentAndCleanup(true)
        self.bkg=nil
    end
    if self.maskBkg then
        self.maskBkg:removeFromParentAndCleanup(true)
        self.maskBkg=nil
    end
end