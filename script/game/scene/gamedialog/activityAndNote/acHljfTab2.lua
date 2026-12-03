acHljfTab2 ={}
function acHljfTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;

end

function acHljfTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acHljfTab2:updateUI()
    local acVo = acHljfVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            -- self:close()
          end
        else
            if self.tv then
              self.totalLb:setString(getlocal("ac_hljf_lab4",{acVo.score}))

              local acVo=acHljfVoApi:getAcVo()
              self.cellLen=SizeOfTable(acHljfVoApi:getShopList())

              local recordPoint=self.tv:getRecordPoint()
              self.tv:reloadData()
              self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acHljfTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acHljfTab2:initTableView()
    self:initTitle()

    local vo=acHljfVoApi:getAcVo()
    local totalLb=GetTTFLabel(getlocal("ac_hljf_lab4",{vo.score}),G_getLS(25,20))
    totalLb:setAnchorPoint(ccp(0,1))
    totalLb:setPosition(30,G_VisibleSizeHeight-320)
    self.bgLayer:addChild(totalLb)
    self.totalLb=totalLb

    self.cellLen=SizeOfTable(acHljfVoApi:getShopList())
    self.cellH=160
    self.checkSpTb={}

    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight-400),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(30,35))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:updateUI()
end

function acHljfTab2:initTitle()
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(46, 39, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acHljfVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal("ac_hljf_tab2_desc"),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        G_dadian2("ac_hljf_3",1)
        local sd=smallDialog:new()
        local tabStr = {"\n",getlocal("ac_hljf_tab2_info3"),getlocal("ac_hljf_tab2_info2"),getlocal("ac_hljf_tab2_info1"),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)
end

function acHljfTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth-60,self.cellH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(20, 20, 10, 10),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,self.cellH-15))
    backSprie:setPosition(ccp((G_VisibleSizeWidth-60)/2,15))
    backSprie:setAnchorPoint(ccp(0.5,0))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)

    local keys={"goodsproce_a1","goodsproce_a2","goodsproce_a3","goodsproce_a4"}
    local picNames={"acGoodsproce_a1","acGoodsproce_a2","acGoodsproce_a3","acGoodsproce_a4"}

    local acVo=acHljfVoApi:getAcVo()
    local cfg=acHljfVoApi:getShopList()[idx+1]
    local curCostNum=cfg.num
    local hasCostNum=acVo.score
    local maxBuyNum=cfg.limit
    local curBuyNum=maxBuyNum-(acVo.task[cfg.index] or maxBuyNum)
    local award = FormatItem(cfg.r)[1]

    local fontSize = G_getLS(22,16)
    local nameLb=GetTTFLabelWrap(award.name.."(".. curBuyNum .. "/" .. maxBuyNum ..")",G_getLS(G_t4,20),CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    nameLb:setAnchorPoint(ccp(0,0.5))
    nameLb:setPosition(ccp(140,self.cellH-50))
    backSprie:addChild(nameLb)

    local descLb=GetTTFLabelWrap(getlocal(award.desc),fontSize-2,CCSizeMake(280,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0,1))
    descLb:setPosition(ccp(nameLb:getPositionX(),self.cellH-70-10))
    backSprie:addChild(descLb)

    local icon,iconScale
    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    icon,iconScale=G_getItemIcon(award,100,true,self.layerNum,checkTvScroll)
    icon:setTouchPriority(-(self.layerNum-1)*20-2)
    icon:setAnchorPoint(ccp(0,0.5))
    icon:setPosition(20,self.cellH*0.5-15+5)
    backSprie:addChild(icon)
    local numLb=GetTTFLabel("x"..FormatNumber(award.num),25/iconScale)
    numLb:setAnchorPoint(ccp(1,0))
    numLb:setTag(88)
    numLb:setPosition(icon:getContentSize().width-5,5)
    icon:addChild(numLb)

    local priceLb2=GetTTFLabel(getlocal("ac_hljf_lab9",{cfg.num}),22)
    priceLb2:setAnchorPoint(ccp(0.5,0.5))
    priceLb2:setPosition(ccp(505,95))
    backSprie:addChild(priceLb2)

    local function touchGaojisp(a,b,idxs)
        local str= acHljfVoApi:getCheckTb(idxs)
        local isV=false
        if str and str=="true" then
            isV=false
        else
            isV=true
        end   
        self.checkSpTb[idxs]:setVisible(isV)
        print("setv......",isV,"set.....",idxs,isV)
        acHljfVoApi:setCheckTb(idxs,isV) 
        self:updateUI()
    end

    local gaojiLabel = GetTTFLabel(getlocal("ac_hljf_lab2"),G_getLS(22,16))
    gaojiLabel:setAnchorPoint(ccp(1,0.5))
    gaojiLabel:setPosition(ccp(550,self.cellH-35))
    backSprie:addChild(gaojiLabel)

    local checkGaoji = LuaCCSprite:createWithSpriteFrameName("ac_hljf_select1.png",touchGaojisp)
    checkGaoji:setAnchorPoint(ccp(0,0.5))
    checkGaoji:setTouchPriority(-(self.layerNum-1)*20-4)
    checkGaoji:setPosition(gaojiLabel:getPositionX()+2,gaojiLabel:getPositionY())
    checkGaoji:setTag(cfg.index)
    checkGaoji:setScale(0.6)
    backSprie:addChild(checkGaoji)

    checkBtn1 = CCSprite:createWithSpriteFrameName("ac_hljf_select2.png")
    checkBtn1:setPosition(getCenterPoint(checkGaoji))
    checkGaoji:addChild(checkBtn1,1)
    self.checkSpTb[cfg.index]=checkBtn1
    local str= acHljfVoApi:getCheckTb(cfg.index)
    if str and str=="true" then
        checkBtn1:setVisible(true)
    else
        checkBtn1:setVisible(false)
    end

    if hasCostNum<curCostNum then
        priceLb2:setColor(G_notOwnedColor)
    else
        priceLb2:setColor(G_textColor)
    end

    local exchangeNum = maxBuyNum-curBuyNum
    if exchangeNum < 0 then
        exchangeNum = 0
    end

    local function onClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 

        local function duihuan(useNum)
            -- local useNum = 1
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.hljf then
                    G_dadian2("ac_hljf_6",1)
                    acHljfVoApi:updateData(sData.data.hljf)
                    FormatItem2(sData.data.hljf.r,true,true)
                    self:updateUI()
                end
            end
            socketHelper:hljf_exchange(tag,useNum,realSwitchSubTab)
        end
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            PlayEffect(audioCfg.mouseClick)
            local maxNum = math.min(exchangeNum,math.floor(hasCostNum/curCostNum))
            smallDialog:showUsePropsDialog2("TankInforPanel.png",CCSizeMake(550,550),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,award,duihuan,maxNum,true,"ac_hljf_lab1",curCostNum)
        end
    end
    local buyItem = GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall.png",onClick,cfg.index,getlocal("code_gift"),25)
    buyItem:setScale(0.8)
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(G_VisibleSizeWidth-135,40+5))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyBtn)

    if exchangeNum<1 or hasCostNum<curCostNum then
        buyItem:setEnabled(false)
    else
        buyItem:setEnabled(true)
    end

    cell:addChild(backSprie,1)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end


