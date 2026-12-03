acGerrecall2Tab3 ={}
function acGerrecall2Tab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acGerrecall2Tab3:init(layerNum,parent,bkgW,bkgH)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.bkgW=bkgW
    self.bkgH=bkgH

    self:initTitle()
    self:initTableView()
    return self.bgLayer
end

function acGerrecall2Tab3:initTitle()
    local addy=50
    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setPosition(ccp(self.bkgW*0.5, self.bkgH-60-addy))
    self.bgLayer:addChild(timeTime,3)
    local vo = acGerrecallVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.et)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), self.bkgH - 85-addy)
      self.bgLayer:addChild(timeLb,3)
      -- timeLb:setColor(ccc3(243,209,92))
    end

    local desLabel,llb = G_LabelTableView(CCSizeMake(380,68),getlocal("ac_movgazh2_tab3_desc"),22,kCCTextAlignmentLeft)
    llb:setColor(ccc3(101,227,254))
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setPosition(ccp((self.bkgW-380)*0.5+10, self.bkgH-180-addy))
    self.bgLayer:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_movgazh1_tab3_info1"),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(self.bkgW - 50, self.bkgH - 110-addy))
    self.bgLayer:addChild(menuDesc,1)
end

function acGerrecall2Tab3:initTableView()
	local vo=acGerrecallVoApi:getAcVo()
    local rdTb=self:getShopTb()
    local resNums = SizeOfTable(rdTb)
    local hangNum = math.ceil(resNums/4)
    self.cellH = 255*hangNum+20

    -- local listBkg=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function()end)
    -- listBkg:setContentSize(CCSizeMake(self.bkgW-20,self.bkgH-255))
    -- listBkg:setAnchorPoint(ccp(0.5,0))
    -- listBkg:setPosition(ccp(self.bkgW*0.5,5))
    -- self.bgLayer:addChild(listBkg)

	local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bkgW,self.bkgH-265),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,10))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acGerrecall2Tab3:eventHandler( handler,fn,idx,cel)
    
if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return CCSizeMake(self.bkgW, self.cellH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local vo=acGerrecallVoApi:getAcVo()
    self:pushRes(cell)
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acGerrecall2Tab3:getShopTb()
    local vo=acGerrecallVoApi:getAcVo()
    local list=vo.shopList[vo.sid]
    return FormatItem(list.reward,true,true),list.price,list.value,list.limit,list.color
end

function acGerrecall2Tab3:pushRes(inBglayer)
    local vo=acGerrecallVoApi:getAcVo()
    local rdTb,priceTb,valueTb,limit,colorTb=self:getShopTb()
    local cellH=self.cellH
    local resNums = SizeOfTable(rdTb)
    local hangNum = math.ceil(resNums/2)
    local picShowPos = G_VisibleSizeWidth-80
    local m = 0
    local n = 10
    for i=1,hangNum do
        for j=1,3 do
            m=m+1
            n =n+1
            if  m <= resNums then
                local itemH=255
                local needWidth = 100+5*j+picShowPos*0.32*(j-1)
                
                local strHeightPos=nil
                local picScale = nil
                local ix=(i-1)*3+j
                local award=rdTb[ix]
                local costNum = priceTb[ix]--原价
                local halfNum = valueTb[ix]--现价
                local limitNum = limit--总数量
                local hasNum = limit-vo.sh[ix]--剩余数量
                local picStr =award.pic
                local picNums =award.num
                local colorIdx=colorTb[ix]--背景颜色
                
                local addy=35
                local sellBkg = LuaCCScale9Sprite:createWithSpriteFrameName("acGerrecall_shopItem_bkg"..colorIdx..".png",CCRect(35,100,1,1),function()end)
                sellBkg:setContentSize(CCSizeMake(165,itemH-5))
                sellBkg:setAnchorPoint(ccp(0.5,0.5))
                sellBkg:setPosition(ccp(needWidth,cellH-(itemH+10)*(i-0.5)-10))
                inBglayer:addChild(sellBkg)

                local pic = G_getItemIcon(award,100,true,self.layerNum)
                pic:setTouchPriority(-(self.layerNum-1)*20-2);
                pic:setAnchorPoint(ccp(0.5,0.5))
                pic:setPosition(ccp(sellBkg:getPositionX(),sellBkg:getPositionY()+32+addy))
                inBglayer:addChild(pic,1)
                pic:setScale(85/pic:getContentSize().width)
                strHeightPos = sellBkg:getPositionY()-25+addy --pic:getPositionY()-pic:getContentSize().height*0.5-5
                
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

                local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
                -- goldIcon:setScale(0.8)
                goldIcon:setAnchorPoint(ccp(0,1))
                goldIcon:setPosition(ccp(pic:getPositionX()-50,strHeightPos+3))
                inBglayer:addChild(goldIcon,1)
                
                local costStr = GetTTFLabel(costNum,22)
                costStr:setAnchorPoint(ccp(0,0.5))
                costStr:setPosition(ccp(goldIcon:getPositionX()+35,strHeightPos+2))
                inBglayer:addChild(costStr,1)
                costStr:setColor(G_ColorRed)

                local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
                rline:setAnchorPoint(ccp(0,0.5))
                rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
                rline:setPosition(ccp(costStr:getPositionX(),strHeightPos+3))
                inBglayer:addChild(rline,1)

                local costStr2 = GetTTFLabel(halfNum,22)
                costStr2:setAnchorPoint(ccp(0,0.5))
                costStr2:setColor(G_ColorYellow)
                costStr2:setPosition(ccp(costStr:getPositionX(),strHeightPos-20))
                inBglayer:addChild(costStr2,1)

                local saleNum = string.format("%.2f",(costNum-halfNum)/costNum)*100
                local sellIcon = CCSprite:createWithSpriteFrameName("double11_bkg_price.png")
                sellIcon:setPosition(ccp(sellBkg:getPositionX()+50,sellBkg:getPositionY()+82))
                sellIcon:ignoreAnchorPointForPosition(false)
                sellIcon:setAnchorPoint(ccp(0.5,0.5))
                sellIcon:setScale(0.8)
                inBglayer:addChild(sellIcon,2)

                local saleNumStr = GetTTFLabel("-"..saleNum.."%",25)
                saleNumStr:setAnchorPoint(ccp(0.5,0.5))
                saleNumStr:setPosition(getCenterPoint(sellIcon))
                sellIcon:addChild(saleNumStr)

                local lineSp=CCSprite:createWithSpriteFrameName("double11_line.png")
                lineSp:setAnchorPoint(ccp(0.5,0.5))
                lineSp:setScaleX((sellBkg:getContentSize().width-25)/lineSp:getContentSize().width)
                lineSp:setPosition(ccp(pic:getPositionX(),strHeightPos-40))
                inBglayer:addChild(lineSp,1)

                local proLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{hasNum,limitNum}),25)
                proLb:setAnchorPoint(ccp(0.5,0.5))
                proLb:setPosition(pic:getPositionX(),strHeightPos-60)
                inBglayer:addChild(proLb)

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
                        if playerVo.gems<halfNum then
                            local function jumpGemDlg()
                                vipVoApi:showRechargeDialog(self.layerNum+1)
                            end
                            smallDialog:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),jumpGemDlg,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{halfNum,playerVo.gems,halfNum-playerVo.gems}),nil,self.layerNum+1)
                            do return end
                        end

                        local function callFun(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true and sData.data.gerrecall then
                                playerVoApi:setGems(playerVoApi:getGems() - halfNum)
                                acGerrecallVoApi:updata(sData.data.gerrecall) 
                                FormatItem2(sData.data.gerrecall.reward,true,true)
                                self:updateUI()
                            end
                        end
                        socketHelper:gerrecall_lsshop(tag,callFun)
                    end
                end
			    local btnItem1=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",touch,ix,getlocal("buy"),25,11)
			    btnItem1:setAnchorPoint(ccp(0.5,0))
			    btnItem1:setScale(0.7)
			    local btn1=CCMenu:createWithItem(btnItem1);
			    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
			    btn1:setPosition(ccp(pic:getPositionX(),strHeightPos-125))
			    inBglayer:addChild(btn1,10)

                if hasNum<1 then
                    btnItem1:setEnabled(false)
                    proLb:setColor(G_ColorRed)
                end
            end
        end
    end
end

function acGerrecall2Tab3:updateUI()
    local vo = acGerrecallVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        else
            if self.tv then
                self.tv:reloadData()
            end
        end
    end
end

function acGerrecall2Tab3:dispose()
    -- if self.bgLayer then
    --     self.bgLayer:removeFromParentAndCleanup(true)
    --     self.bgLayer=nil
    -- end
end
