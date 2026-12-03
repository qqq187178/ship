acWqyfTab2=commonDialog:new()

function acWqyfTab2:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self

	return nc
end	

function acWqyfTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acWqyfTab2:initTableView()
  local vo = acWqyfVoApi:getAcVo()
    local topBkg = G_addSp(self.bgLayer, ccp(0,G_SH-150), "acWqyf_banner_new.png", {anchorCcp=ccp(0,1), childNum=0})
    local bkgW = G_getW(topBkg)
    local bkgH = G_getH(topBkg)
    -- local bkgSp = G_addSp_noPlist(self.bgLayer, "public/acWqyf_bkg_new.jpg", ccp(0,G_getPy(topBkg)-bkgH), {anchorCcp=ccp(0,1), childNum=0})
    -- bkgSp:setScaleY(G_getPy(bkgSp)/G_getH(bkgSp))

    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.st, vo.acEt, ccp(G_SW/2, G_SH - 160), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb1:setColor(G_ColorBlue)
    timeLb2:setColor(G_attributeColor)

    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 2, "ac_wqyf_tab2_info",{touchNum=9, scale=1, paramTb={{},{vo.gems}}})

    local desTv, desLabel = G_LabelTableView(CCSizeMake(bkgW-40, 65),getlocal("ac_wqyf_desc_tab2"),22,kCCTextAlignmentLeft)
    topBkg:addChild(desTv)
    desTv:setPosition(ccp(20,5))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(120)

  local function callBack(...)
     return self:eventHandler(...)
  end
	local hd= LuaEventHandler:createHandler(callBack)

  local tvH=G_getPy(topBkg)-bkgH-10-25
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,tvH),nil)
	self.bgLayer:addChild(self.tv)
	self.tv:setPosition(ccp(0,25))
	self.tv:setAnchorPoint(ccp(0,0))
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
	self.tv:setMaxDisToBottomOrTop(120)
end

function acWqyfTab2:eventHandler(handler,fn,idx,cel)
  local vo=acWqyfVoApi:getAcVo()
  local cellW = G_SW
  local cellH = 410

  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(cellW,cellH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    
    local bkg1 = G_addScale9Sp(cell, ccp(10,cellH), "acTopBkg.png", CCRect(0, 0, 0, 0), CCSizeMake(G_SW-20, 220), {anchorCcp=ccp(0,1), childNum=1})
    local titleBkg = G_addSp(bkg1,ccp(0,G_getH(bkg1)-5),"acWqyf_title2_new.png",{anchorCcp=ccp(0,1)})

    local vo=acWqyfVoApi:getAcVo()
    local maxPayNum=vo.gems
    local curPayNum=vo.g
    local canDrawNum=math.floor((curPayNum-maxPayNum*vo.gn)/maxPayNum)
    local reward = FormatItem(vo.chargereward,false,true)
    local len = SizeOfTable(reward)
    local sx = 65

    local titleLb1 = G_addLb(titleBkg, ccp(15, G_getH(titleBkg)*0.5), getlocal("activity_silentHunter_small_title1",{maxPayNum}), G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
    local descLb1 = G_addLb(bkg1, ccp(15, 10), getlocal("ac_wqyf_lab1",{canDrawNum}), G_getLS(20,18), {anchorCcp=ccp(0,0), fColor=ccc3(168,168,168)})

    for k,v in pairs(reward) do
      local picIcon,scale =G_getItemIcon(v,80,true,self.layerNum,function()end)
      picIcon:setAnchorPoint(ccp(0.5,0.5))
      picIcon:setTouchPriority(-(self.layerNum-1) * 20 - 2)
      picIcon:setPosition(ccp(sx+100*(k-1), bkg1:getPositionY()-bkg1:getContentSize().height*0.5+20))
      cell:addChild(picIcon,1)
      local iconNum = v.num
      local iconLabel = GetTTFLabel("x"..iconNum,25)
      iconLabel:setAnchorPoint(ccp(1,0))
      iconLabel:setPosition(ccp(picIcon:getContentSize().width-4,4))
      picIcon:addChild(iconLabel,1)
      iconLabel:setScale(1/scale)
    end
    AddProgramTimer(bkg1,ccp(220,60),21,22,"","acWqyf_proBkg_new.png","acWqyf_pro_new.png",23,nil,nil,nil,22)
    local timePro = bkg1:getChildByTag(21);
    timePro=tolua.cast(timePro,"CCProgressTimer")
    timePro:setPercentage(((curPayNum%maxPayNum)/maxPayNum)*100);

    local lableExp = timePro:getChildByTag(22);
    lableExp=tolua.cast(lableExp,"CCLabelTTF")
    lableExp:setString((curPayNum%maxPayNum).."/"..maxPayNum)

    local function goTiantang()
      if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
          if G_checkClickEnable()==false then
              do
                  return
              end
          else
              base.setWaitTime=G_getCurDeviceMillTime()
          end

          local function callBack(fn,data)
              local ret,sData = base:checkServerData(data)
              if ret==true then
                  if sData and sData.data then
                      if sData.data.wqyf then
                          acWqyfVoApi:updata(sData.data.wqyf)
                          FormatItem2(sData.data.wqyf.reward,true,true)
                      end
                  end
                  self:updateUI()
              end
          end
          socketHelper:wqyf_creward(callBack)        
      end
    end
    local getItem
    local function goPayHandler(tag,object)
        PlayEffect(audioCfg.mouseClick)
        G_closeAllCommonDialog()
        vipVoApi:showRechargeDialog(self.layerNum+1)
    end
    if canDrawNum>0 then
      getItem=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",goTiantang,nil,getlocal("activity_silentHunter_drawBtn",{canDrawNum}),22)
    else
      getItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",goPayHandler,nil,getlocal("recharge"),22)
    end
    local getBtn=CCMenu:createWithItem(getItem);
    getBtn:setTouchPriority(-(self.layerNum-1)*20-2);
    getBtn:setAnchorPoint(ccp(1,0))
    getBtn:setPosition(ccp(cellW-110,descLb1:getPositionY()+120))
    bkg1:addChild(getBtn)

    local bkg2 = G_addScale9Sp(cell, ccp(10,0), "acTopBkg.png", CCRect(0, 0, 0, 0), CCSizeMake(G_SW-20, 180), {anchorCcp=ccp(0,0), childNum=1})
    local titlbkg2 = G_addSp(bkg2,ccp(0,G_getH(bkg2)),"acWqyf_title1_new.png",{anchorCcp=ccp(0,1)})
    local titleLb2 = G_addLb(titlbkg2, ccp(15, G_getH(titlbkg2)*0.5), getlocal("ac_wqyf_lab2"), G_getLS(20,18), {anchorCcp=ccp(0,0.5)})

    local rd=FormatItem(vo.combinNeed,false,true)
    local rd1=rd[1]
    local rd2=rd[2]
    local rd3=FormatItem(vo.pieces)[1]
    local sy=G_getH(bkg2)-90
    local maxDuiNum=vo.combinLimit
    local canDuiNum_a1=math.floor(vo.a1/rd1.num)
    local canDuiNum_b1=math.floor(vo.b1/rd2.num)
    local canDuiNum=math.min(maxDuiNum-vo.cn,canDuiNum_a1,canDuiNum_b1)
    local descLb2 = G_addLb(bkg2, ccp(15, 10), getlocal("ac_wqyf_lab3",{maxDuiNum-vo.cn,maxDuiNum}), G_getLS(20,18), {anchorCcp=ccp(0,0), fColor=ccc3(168,168,168)})

    local picIcon =G_getItemIcon(rd1,80,true,self.layerNum,function()end)
    picIcon:setAnchorPoint(ccp(0.5,0.5))
    picIcon:setTouchPriority(-(self.layerNum-1) * 20 - 2)
    picIcon:setPosition(ccp(65, sy))
    cell:addChild(picIcon,1)
    local iconLabel = GetTTFLabel(vo.a1.."/"..rd1.num,25)
    iconLabel:setAnchorPoint(ccp(1,0))
    iconLabel:setPosition(ccp(picIcon:getContentSize().width-4,4))
    picIcon:addChild(iconLabel,1)
    -- iconLabel:setScale(picIcon:getContentSize().width*0.2/25)

    local plusSp = G_addSp(bkg2,ccp(picIcon:getPositionX()+picIcon:getContentSize().width-35,sy),"acWqyf_add.png",{anchorCcp=ccp(1,0.5), scale=0.8})

    local picIcon2 =G_getItemIcon(rd2,80,true,self.layerNum,function()end)
    picIcon2:setAnchorPoint(ccp(0.5,0.5))
    picIcon2:setTouchPriority(-(self.layerNum-1) * 20 - 2)
    picIcon2:setPosition(ccp(plusSp:getPositionX()+plusSp:getContentSize().width+30, sy))
    cell:addChild(picIcon2,1)
    local iconLabel2 = GetTTFLabel(vo.b1.."/"..rd2.num,25)
    iconLabel2:setAnchorPoint(ccp(1,0))
    iconLabel2:setPosition(ccp(picIcon2:getContentSize().width-4,4))
    picIcon2:addChild(iconLabel2,1)
    -- iconLabel2:setScale(1/25)

    local dengSp = G_addSp(bkg2,ccp(picIcon2:getPositionX()+picIcon2:getContentSize().width-3,sy),"acWqyf_jt.png",{anchorCcp=ccp(1,0.5), scale=0.8})

    local picIcon3,scale3 =G_getItemIcon(rd3,80,true,self.layerNum,function()end)
    picIcon3:setAnchorPoint(ccp(0.5,0.5))
    picIcon3:setTouchPriority(-(self.layerNum-1) * 20 - 2)
    picIcon3:setPosition(ccp(dengSp:getPositionX()+dengSp:getContentSize().width+10, sy))
    cell:addChild(picIcon3,1)
    local iconLabel3 = GetTTFLabel("x"..rd3.num,25)
    iconLabel3:setAnchorPoint(ccp(1,0))
    iconLabel3:setPosition(ccp(picIcon3:getContentSize().width-4,4))
    picIcon3:addChild(iconLabel3,1)
    iconLabel3:setScale(1/scale3)


    local function buyHandler()
      if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
          if G_checkClickEnable()==false then
              do
                  return
              end
          else
              base.setWaitTime=G_getCurDeviceMillTime()
          end

          local function callBack(fn,data)
              local ret,sData = base:checkServerData(data)
              if ret==true then
                  local reward={}
                  if sData and sData.data then
                      if sData.data.wqyf then
                        acWqyfVoApi:updata(sData.data.wqyf)
                        FormatItem2(sData.data.wqyf.reward,true,true)
                      end
                  end
                  self:updateUI()
              end
          end
          -- local function touchBuy()
            	local num=canDuiNum
              socketHelper:wqyf_exchange(num,callBack)        
          -- end
          -- local smallD=smallDialog:new()
          -- smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("activity_silentHunter_buyTip",{price2}),nil,self.layerNum+1)
      end
    end
    local buyItem=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",buyHandler,nil,getlocal("activity_loversDay_tab2"),22)
    
    local buyBtn=CCMenu:createWithItem(buyItem);
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2);
    buyBtn:setAnchorPoint(ccp(1,0))
    buyBtn:setPosition(ccp(cellW-110,descLb2:getPositionY()+80))
    bkg2:addChild(buyBtn)

    if canDuiNum>0 then
      buyItem:setEnabled(true)
    else
      buyItem:setEnabled(false)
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

function acWqyfTab2:updateUI()
	local acVo = acWqyfVoApi:getAcVo()
	if acVo ~= nil then
		if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
		  if self ~= nil then
		    self:close()
		  end
		elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
		  -- local recordPoint = self.tv:getRecordPoint()
		  self.tv:reloadData()
		  -- self.tv:recoverToRecordPoint(recordPoint)
		end
	end
end

function acWqyfTab2:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
end

