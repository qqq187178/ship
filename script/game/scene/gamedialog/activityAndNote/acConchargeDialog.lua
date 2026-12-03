acConchargeDialog=commonDialog:new()

function acConchargeDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.selectIdxTb={}
    return nc
end

function acConchargeDialog:doUserHandler()
    G_addSp_noPlist(self.bgLayer,"public/acConcharge/acConcharge_banner.jpg",ccp(G_SW/2,G_SH-80),{anchorCcp=ccp(0.5,1)})
    if self.bottomforbidSp then
        self.bottomforbidSp:setPosition(ccp(9999,0))
    end
    -- self:showActivityBg(100)

    local titleW = G_VisibleSizeWidth - 20
    local titileH = 260

    local function cellClick(hd,fn,idx)
    end
    -- local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),cellClick)
    -- backSprie:setAnchorPoint(ccp(0.5,1))
    -- backSprie:setContentSize(CCSizeMake(titleW, titileH))
    -- backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 90))
    -- self.bgLayer:addChild(backSprie)
    

    local function touch(tag,object)
      local sd=smallDialog:new()
      local labelTab={"\n",getlocal("ac_concharge_info2"),"",getlocal("ac_concharge_info1"),"\n"}
      local dialogLayer=sd:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,labelTab,25)
      sceneGame:addChild(dialogLayer,self.layerNum+1)
    end

    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(G_SW-40,G_SH-120))
    self.bgLayer:addChild(menuDesc,1)
    

    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),24)
    acLabel:setAnchorPoint(ccp(0.5,1))
    acLabel:setPosition(ccp(180 + (G_SW- 180)/2, G_SH -100))
    acLabel:setColor(G_ColorYellow2)
    self.bgLayer:addChild(acLabel)

    local acVo = acConchargeVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(timeStr,24)
    messageLabel:setAnchorPoint(ccp(0.5,1))
    messageLabel:setPosition(ccp(acLabel:getPositionX(), acLabel:getPositionY() - acLabel:getContentSize().height - 10))
    self.bgLayer:addChild(messageLabel)
    messageLabel:setColor(G_ColorYellow2)

    G_addSp(self.bgLayer,ccp(300,G_SH-330),"ac_concharge_wordBg.png",{anchorCcp=ccp(0,0)})

    local desTv, desLabel = G_LabelTableView(CCSizeMake(self.bgLayer:getContentSize().width-380, 200),getlocal("ac_concharge_desc"),22,kCCTextAlignmentLeft)
    desTv:setAnchorPoint(ccp(0,0))
    desTv:setPosition(ccp(360,G_SH-340))
    self.bgLayer:addChild(desTv,2)
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(50)

    -- local girlSp=CCSprite:createWithSpriteFrameName("guideHelperGirl.png")
    -- girlSp:setAnchorPoint(ccp(0.5,0))
    -- girlSp:setScale(0.7)
    -- girlSp:setPosition(ccp(100, 4))
    -- self.bgLayer:addChild(girlSp)
end

function acConchargeDialog:initTableView()
    local function callFun()
        if self and self.bgLayer and self.panelLineBg then
            self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
            self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 370))
            self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2+10, 20))
            self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

            local vo=acConchargeVoApi:getAcVo()
            self.tvLen=#vo.rewardTb1

            local function callBack(...)
                 return self:eventHandler(...)
            end
            local hd= LuaEventHandler:createHandler(callBack)
            self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight - 380),nil)
            self.bgLayer:addChild(self.tv)
            self.tv:setPosition(ccp(10,0))
            self.tv:setAnchorPoint(ccp(0,0))
            self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
            self.tv:setMaxDisToBottomOrTop(120)
        end
    end

    local function getRawardCallback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            local acData=sData.data.concharge
            if acData then
                acConchargeVoApi:updata(acData)
                callFun()
            end
        end
    end
    socketHelper:concharge_refresh(getRawardCallback)
end


function acConchargeDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.tvLen
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth - 40,130)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acConchargeVoApi:getAcVo()
    local curCfg=vo.rewardTb1[idx+1]
    -- local rdTb=FormatItem(curCfg.gift,true,true)
    local rdTb=FormatItem(vo.rewardTb1[idx+1].gift,true,true)
    local curNum=vo.gem
    local maxNum=curCfg.rechargeNum
    local isDraw=vo.charge[idx+1]==2
    local canDraw=(curNum>=maxNum and isDraw==false)
    if curNum>=maxNum then
        curNum=maxNum
    end
    local midRd=vo.rlog[idx+1]
    if vo.rewardTb1 and  vo.rewardTb1[idx+1] and vo.rewardTb1[idx+1].concharge then --可选奖励
        if midRd~=nil and midRd~={} and #midRd>0 then
            local rdTb1 =FormatItem2(midRd,nil,nil,nil,nil,nil,nil,true)
            rdTb[1] = rdTb1[1]
        end
    end

    local itemH = 160
    local itemW = G_VisibleSizeWidth - 40
    local CenterY = itemH/2
    local function cellClick()
    end
    local backSprie =G_addSp(cell,ccp(0,0),"ac_concharge_cellBg.png",{anchorCcp=ccp(0,0)})
    -- local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_concharge_cellBg.png",CCRect(40, 70, 10, 10),cellClick)
    -- backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, itemH - 4))
    -- backSprie:setAnchorPoint(ccp(0,0))
    -- backSprie:setPosition(ccp(10,4))
    -- cell:addChild(backSprie,1)

    -- G_addSp(cell,ccp(0,0),"ac_concharge_cellBg.png",{anchorCcp=ccp(0,0)})
    -- local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("allianceWar2_reward_bg.png",CCRect(40, 40, 10, 10),cellClick)
    -- rewardBg:setContentSize(CCSizeMake(itemW-200,100))
    -- rewardBg:setAnchorPoint(ccp(0,0))
    -- rewardBg:setPosition(ccp(10,10))
    -- backSprie:addChild(rewardBg)

    local function callBack2(handler,fn,idxs,cell)
        return self:eventHandler2(handler,fn,idxs,cell,rdTb,idx+1)
    end
    local hd2= LuaEventHandler:createHandler(callBack2)
    self.tv2=LuaCCTableView:createHorizontalWithEventHandler(hd2,CCSizeMake(G_VisibleSizeWidth-250,100),nil)
    self.tv2:setAnchorPoint(ccp(0,0))
    self.tv2:setPosition(ccp(15,5))
    backSprie:addChild(self.tv2,3)
    if #rdTb>4 then
      self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
      self.tv2:setMaxDisToBottomOrTop(120)
    end

    local titleLb = GetTTFLabel(getlocal("ac_concharge_lab1",{maxNum}),24)
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(20, backSprie:getContentSize().height-20)
    backSprie:addChild(titleLb)

    local descStr1,lbColor,descStr2
    if isDraw == false then
        descStr2 = getlocal("activity_jinjiezhuangbei_1")
        descStr1 = getlocal("scheduleChapter",{curNum,maxNum})
        if canDraw == true then 
            lbColor =  G_ColorEquipGreen
            local function rewardHandler(tag,object)
                PlayEffect(audioCfg.mouseClick)
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                       base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    
                    local function getRawardCallback(fn,data)
                        local ret,sData = base:checkServerData(data)
                        if ret==true then
                            local acData=sData.data.concharge
                            if acData then
                                acConchargeVoApi:updata(acData)
                                if acData.reward then
                                    FormatItem2(acData.reward,true,true)
                                end
                                self:update()
                            end
                        end
                    end
                    local sendStr=""
                    local sendIdxTb=self.selectIdxTb[idx+1]
                    local function getKey(iids)
                      -- print(idx+1)
                      --   G_dayin(vo.rewardTb1[idx+1].gift)
                        local rd=rdTb[iids]
                        -- print(iids,rd.key,string.sub(rd.key,8),"xxxxx...kkddkd")
                        -- G_dayin(rdTb)
                        return string.sub(rd.key,8)
                    end
                    for k,v in pairs(sendIdxTb) do
                        if v<1 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_concharge_lab4"),28)
                            self:showSelectDialog(rdTb[k].num,idx+1,k)
                            do return end
                        end
                        sendStr=sendStr..getKey(k).."_"..v
                        if k<#sendIdxTb then
                          sendStr=sendStr..","
                        end
                        -- print(k,v,sendStr)
                    end
                    -- print(idx+1)
                    -- G_dayin(self.selectIdxTb)
                    -- G_dayin(sendIdxTb)
                    -- print(sendStr)
                    if sendStr=="" then
                        sendStr=nil
                    end
                    socketHelper:concharge_reward(idx+1,sendStr,getRawardCallback)
                end
            end   
            local rewardBtn=GetButtonItem("newUI_btn2.png","newUI_btn2.png","newUI_btn2.png",rewardHandler,idx+1,getlocal("daily_scene_get"),26)
            rewardBtn:setAnchorPoint(ccp(0.5,0.5))
            local rewardMenu=CCMenu:createWithItem(rewardBtn)
            rewardMenu:setPosition(ccp(backSprie:getContentSize().width - 97,CenterY - 30))
            rewardMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:addChild(rewardMenu)
        else
            lbColor =  G_ColorRed
            local function getHandler(tag,object)
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    G_closeAllCommonDialog()
                    vipVoApi:showRechargeDialog(self.layerNum+1)
                end
            end   
            local getBtn=GetButtonItem("newUI_btn1.png","newUI_btn1.png","newUI_btn1.png",getHandler,idx+1,getlocal("activity_heartOfIron_goto"),26)
            getBtn:setAnchorPoint(ccp(0.5,0.5))
            local getMenu=CCMenu:createWithItem(getBtn)
            getMenu:setPosition(ccp(backSprie:getContentSize().width - 97,CenterY - 30))
            getMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:addChild(getMenu)
        end
    else
        lbColor =  G_ColorEquipGreen
        descStr1 = getlocal("activity_jinjiezhuangbei_2")
        local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
        rightIcon:setAnchorPoint(ccp(0.5,0.5))
        rightIcon:setPosition(ccp(backSprie:getContentSize().width - 97,CenterY-30))
        backSprie:addChild(rightIcon)
    end

    local descLb = GetTTFLabel(descStr1,G_getLS(20,16))
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(ccp(backSprie:getContentSize().width-105,CenterY + 30))
    backSprie:addChild(descLb)
    if lbColor then
      descLb:setColor(lbColor)
    end

    if descStr2 then
      descLb:setAnchorPoint(ccp(0,0.5))
      descLb:setPosition(ccp(backSprie:getContentSize().width-G_getLS(125,100),CenterY + 30))

      local descLb2 = GetTTFLabel(descStr2,G_getLS(20,16))
      descLb2:setAnchorPoint(ccp(1,0.5))
      descLb2:setPosition(ccp(descLb:getPositionX()-5,descLb:getPositionY()))
      backSprie:addChild(descLb2)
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

function acConchargeDialog:eventHandler2(handler,fn,idx,cel,rdTb,sidx)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth-250,90)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acConchargeVoApi:getAcVo()

    if self.selectIdxTb[sidx]==nil then
        self.selectIdxTb[sidx]={}
    end

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false and self.tv2:getScrollEnable()==true and self.tv2:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    for k,v in pairs(rdTb) do
        local icon,iconScale
        local targetItem=nil

        if v.type=="concharge" then
          -- print(self.selectIdxTb[sidx][k],"........",k)
            if self.selectIdxTb[sidx][k]==nil then
                self.selectIdxTb[sidx][k]=0
            end

            local function callFun(showIdx)
                -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false and self.tv2:getScrollEnable()==true and self.tv2:getIsScrolled()==false then
                    self:showSelectDialog(showIdx,sidx,k)
                -- end
            end
            local function callFun2(object,name,showIdx)
                -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false and self.tv2:getScrollEnable()==true and self.tv2:getIsScrolled()==false then
                    self:showSelectDialog(showIdx,sidx,k)
                -- end
            end
            local xxidx=self.selectIdxTb[sidx][k]
            if xxidx>0 then
                targetItem=FormatItem(vo.rewardTb2[v.num],true,true)[xxidx]
                icon,iconScale=G_getItemIcon(targetItem,80,false,self.layerNum+1,callFun,nil,nil,nil,v.num)
            else
                iconScale=1
                icon=LuaCCSprite:createWithSpriteFrameName("ac_concharge_unknown.png",callFun2)
                icon:setScale(0.8)
                icon:setTag(v.num)
            end
            
            local gouSp=CCSprite:createWithSpriteFrameName("ac_concharge_fresh.png")
            gouSp:setAnchorPoint(ccp(1,1))
            gouSp:setScale(1/iconScale)
            gouSp:setPosition(ccp(icon:getContentSize().width,icon:getContentSize().height))
            icon:addChild(gouSp,3)
        else
            targetItem=v
            icon,iconScale=G_getItemIcon(targetItem,80,true,self.layerNum,checkTvScroll)
        end

        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(50+(k-1)*85,30)
        cell:addChild(icon,5)

        if targetItem then
            local numLb=GetTTFLabel("x"..FormatNumber(targetItem.num),20)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setScale(1/iconScale)
            numLb:setPosition(icon:getContentSize().width-5,5)
            icon:addChild(numLb)

            if targetItem.type=="h" and targetItem.eType=="h" then
                numLb:setString("")
                icon:setScale(60/icon:getContentSize().width)
                icon:setPosition(ccp(icon:getPositionX(),icon:getPositionY()+15))
            end
        end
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

function acConchargeDialog:showSelectDialog(showIdx,idx1,idx2)
    local vo=acConchargeVoApi:getAcVo()
    local showTb=FormatItem(vo.rewardTb2[showIdx],true,true)
    self.selectSpTb={}

    -- print(showIdx,idx1,idx2)
    
    local function hideHandler()
          if G_checkClickEnable()==false then
              do return end
          end
          
          if self.touchDialogBg then
              self.touchDialogBg:removeFromParentAndCleanup(true)
              self.touchDialogBg=nil
              self.selectSpTb=nil
          end
          if self.touchDialogBg1 then
            self.touchDialogBg1:removeFromParentAndCleanup(true)
            
          end
          if self.touchDialogBg2 then
            self.touchDialogBg2:removeFromParentAndCleanup(true)
          end
      end
       --遮罩层
      local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),hideHandler)
      touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
      touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
      touchDialogBg:setOpacity(180)
      touchDialogBg:setAnchorPoint(ccp(0,0))
      touchDialogBg:setPosition(ccp(0,0))
      self.bgLayer:addChild(touchDialogBg,3)
      self.touchDialogBg=touchDialogBg

      local addh=450
      local addy=100
    --   if SizeOfTable(showTb)/4>2 then
          addh=520
          addy=130
    --   end
      local bkgSp=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),function()end)
      bkgSp:setContentSize(CCSizeMake(550,addh))
      bkgSp:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
      bkgSp:setAnchorPoint(ccp(0.5,0.5))
      bkgSp:setTouchPriority(-(self.layerNum-1)*20-11)
      touchDialogBg:addChild(bkgSp)

      G_addSp(bkgSp,ccp(bkgSp:getContentSize().width/2,addh-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1),childNum=0})


      local titleLb=GetTTFLabel(getlocal("ac_concharge_lab2"),G_getLS(30,20))
      titleLb:setAnchorPoint(ccp(0.5,0.5))
      titleLb:setPosition(ccp(bkgSp:getContentSize().width*0.5,bkgSp:getContentSize().height-titleLb:getContentSize().height*0.5-5))
      bkgSp:addChild(titleLb)

      local descLb=GetTTFLabelWrap(getlocal("ac_concharge_lab3"),G_getLS(25,20),CCSizeMake(520,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
      descLb:setAnchorPoint(ccp(0.5,0.5))
      descLb:setPosition(ccp(bkgSp:getContentSize().width*0.5,bkgSp:getContentSize().height-titleLb:getContentSize().height*0.5-110))
      bkgSp:addChild(descLb)
      local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH,showIdx,idx1,idx2)
      end

      local callfun2 = function(isMoved)
        self.isMoved = isMoved
      end
      self.rewards = showTb
      self.tv3 = G_addTv(bkgSp,ccp(10,30),self.layerNum+1,CCSizeMake(520,300),callfun,callfun2,110,math.ceil(SizeOfTable(showTb)/4),{anchorCcp=ccp(0,0),touchNum=11})

      self.touchDialogBg1=G_addScale9Sp(bkgSp,ccp(G_getW(bkgSp)/2,G_getH(bkgSp)),"BlackAlphaBg.png",CCRect(0,0,0,0),CCSizeMake(G_SW,G_SH),{anchorCcp=ccp(0.5,0),layerNum=self.layerNum+1,touchNum=10,opacity=1,callFun=hideHandler})

      self.touchDialogBg2=G_addScale9Sp(bkgSp,ccp(G_getW(bkgSp)/2,0),"BlackAlphaBg.png",CCRect(0,0,0,0),CCSizeMake(G_SW,G_SH),{anchorCcp=ccp(0.5,1),layerNum=self.layerNum+1,touchNum=10,opacity=1,callFun=hideHandler})
end

function acConchargeDialog:tvHandler(cell,idx,cellH,showIdx,idx1,idx2)
    for i=1,4,1 do
        local index = idx*4+i
        if self.rewards[index] == nil then
            do return end
        end
        local item = self.rewards[index]

        local isShowInfo=true
        local function getHero(id)
            if id then
                local heroId = heroCfg.soul2hero[id]
                -- print("heroId.....",heroId)
                if heroId then
                    local orderId = heroListCfg[heroId]["fusion"]["p"]
                    return heroId,orderId
                end
            end
            return nil
        end
        local heroId,orderId = getHero(item.key)
        -- print(heroId,orderId,item.key,"........cdfs")
        -- G_dayin(v)
        if item.type=="h" then
        isShowInfo=false
        if item.eType=="h" then
            heroId=item.key
            orderId=item.num
        end
        end
        local function callFun(showIdx)
            base.setWaitTime=G_getCurDeviceMillTime()
            -- print(showIdx,idx1,idx2,"ttt.......")
            self.selectIdxTb[idx1][idx2]=showIdx
            -- G_dayin(self.selectIdxTb)

            for k,v in pairs(self.selectSpTb) do
                if k==showIdx then
                    self.selectSpTb[k]:setVisible(true)
                else
                    self.selectSpTb[k]:setVisible(false)
                end
            end

            if self.tv then
                local recordPoint = self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end

            if isShowInfo==false then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acHuoxianmingjiangHeroInfoDialog"
                local td = acHuoxianmingjiangHeroInfoDialog:new(heroId,orderId)
                local dialog = td:init("PanelHeaderPopup.png",self.layerNum+1,CCRect(168, 86, 10, 10),CCSizeMake(600,800),getlocal("report_hero_message"))
                sceneGame:addChild(dialog,self.layerNum+1)
            end
        end
        local icon,iconScale=G_getItemIcon(item,100,isShowInfo,self.layerNum+1,callFun,nil,nil,nil,index)
        icon:setTouchPriority(-(self.layerNum-1)*20-13)
        icon:setPosition(ccp(130*i-65,55))
        -- icon:setScale(1/iconScale)
        icon:setAnchorPoint(ccp(0.5,0.5))
        cell:addChild(icon)

        local numBkg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
        numBkg:setContentSize(CCSizeMake(50,20))
        numBkg:setAnchorPoint(ccp(1,0))
        numBkg:setScale(1/iconScale)
        numBkg:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numBkg)
        numBkg:setOpacity(0)

        local numLb=GetTTFLabel("x"..FormatNumber(item.num),20)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(ccp(icon:getContentSize().width-10,5))
        numLb:setScale(1/iconScale)
        icon:addChild(numLb)

        local gouSp=CCSprite:createWithSpriteFrameName("monthlysignFreeGetIcon.png")
        gouSp:setAnchorPoint(ccp(0.5,0.5))
        gouSp:setPosition(ccp(40+gouSp:getContentSize().width*0.5,30+gouSp:getContentSize().height*0.5))
        icon:addChild(gouSp)
        gouSp:setScale(0.8/iconScale)
        gouSp:setVisible(false)

        if item.type=="h" and item.eType=="h" then
            icon:setScale(60/icon:getContentSize().width)
            numBkg:setVisible(false)
            numLb:setString("")
        elseif item.type=="pl" then
            icon:setScale(100/icon:getContentSize().width)
        end

        if item.type=="h" then
            gouSp:setPosition(ccp(icon:getContentSize().width-gouSp:getContentSize().width*0.5-30,icon:getContentSize().height-gouSp:getContentSize().height*0.5-35))
        else
            gouSp:setPosition(ccp(icon:getContentSize().width-gouSp:getContentSize().width*0.5,icon:getContentSize().height-gouSp:getContentSize().height*0.5))
        end

        self.selectSpTb[index]=gouSp
    end
    
end

function acConchargeDialog:getCurAward(idx1,idx2)
    local vo=acConchargeVoApi:getAcVo()
    for k,v in pairs(vo.rlog) do
        
    end
end

function acConchargeDialog:update()
    local acVo = acConchargeVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
               self:close()
            end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end


function acConchargeDialog:dispose()
  self=nil
end





