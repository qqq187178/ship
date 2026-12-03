acRepublicHuiDialogForKo=commonDialog:new()

function acRepublicHuiDialogForKo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.isToday=nil
    self.rewardIconList={}
    self.maskList={}
    self.bkgList={}
    self.rewardList={}
    self.flickerList={}
    self.reward={}
    self.flickerPlay=false
    self.btnShow=true
    self.isLottery=false
    self.quick = false
    return nc
end

function acRepublicHuiDialogForKo:doUserHandler()
  self:resetPanelLineBgForActivity(2,G_VisibleSizeHeight-310,nil,true)
end

function acRepublicHuiDialogForKo:initTableView()
    local function touchDialog()
        if(self.flickerPlay == true) then
            self.quick = true
        end
    end
    self.touchBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    self.touchBkg:setTouchPriority(-(self.layerNum-1)*20-10)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    self.touchBkg:setContentSize(rect)
    self.touchBkg:setOpacity(0)
    self.touchBkg:setIsSallow(false) -- 点击事件透下去
    self.touchBkg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(self.touchBkg,10)


    -- self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-35))
    -- self.panelLineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-20,G_VisibleSize.height-95))
    self.isToday=acRepublicHuiVoApi:isRouletteToday()
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-40,G_VisibleSizeHeight-400),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(20,20))
    self.bgLayer:addChild(self.tv,1)
    self.tv:setMaxDisToBottomOrTop(120)

    base:addNeedRefresh(self)
    
    local function touch()
        local td=smallDialog:new()
        local str1=getlocal("activity_republicHui_tip1");
        local str2=getlocal("activity_republicHui_commonBtn");
        local str3=getlocal("activity_republicHui_tip2");
        local str4=getlocal("activity_republicHui_superBtn");
        local str5=getlocal("activity_republicHui_tip3");
        local str6=getlocal("activity_republicHui_tipNote");
        tabStr={" ",str6,"\n",str5,"\n",str4,"\n",str3,"\n",str2,"\n",str1," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,{nil,G_ColorRed,nil,nil,nil,G_ColorGreen,nil,nil,nil,G_ColorGreen,nil,nil,nil})
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    local menuItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,11,nil,nil)
    local menu = CCMenu:createWithItem(menuItem);
    menu:setPosition(ccp(self.bgLayer:getContentSize().width-100,self.bgLayer:getContentSize().height-135));
    menu:setTouchPriority(-(self.layerNum-1)*20-5);
    self.bgLayer:addChild(menu,5);
    
    local actTime=GetTTFLabel(getlocal("activity_timeLabel"),30)
    actTime:setPosition(ccp(100,self.bgLayer:getContentSize().height-135))
    self.bgLayer:addChild(actTime,5);
    actTime:setColor(G_ColorGreen)

    local acVo = acRepublicHuiVoApi:getAcVo()
    if acVo ~= nil then
        local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
        local timeLabel=GetTTFLabel(timeStr,26)
        --timeLabel:setAnchorPoint(ccp(0,0))
        timeLabel:setPosition(ccp(320, self.bgLayer:getContentSize().height-135))
        self.bgLayer:addChild(timeLabel)
    end

    local function touch()
    end
    local capInSet = CCRect(10, 10, 1, 1)
    local descBg =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",capInSet,touch)
    descBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30,200))
    descBg:setAnchorPoint(ccp(0,1))
    descBg:setPosition(ccp(15,G_VisibleSize.height-180))
    self.bgLayer:addChild(descBg,1)

    self.aid,self.tankID,self.needPieceNum,self.needComposeTankNum= acRepublicHuiVoApi:getTankIDAndNeedPartNum()

    local function showInfoHandler()
        require "luascript/script/componet/tankInfoDialog"
        tankInfoDialog:create(nil,self.tankID,self.layerNum+1, nil)
    end
    -- local tankIcon = LuaCCSprite:createWithSpriteFrameName(tankCfg[self.tankID].icon,showInfoHandler)
    -- tankIcon:setTouchPriority(-(self.layerNum-1)*20-5)
    -- tankIcon:setAnchorPoint(ccp(0,0.5))
    -- tankIcon:setPosition(ccp(10,descBg:getContentSize().height/2))
    -- descBg:addChild(tankIcon)

    local tankName = getlocal(tankCfg[self.tankID].name)
    local descTv=G_LabelTableView(CCSize(350,180),getlocal("activity_republicHui_tankDesc",{tankName}),25,kCCTextAlignmentCenter)
 	descTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    descTv:setPosition(ccp(50,10))
    descBg:addChild(descTv,2)
    descTv:setMaxDisToBottomOrTop(50)

    local posX = descBg:getContentSize().width-100

    local pieceNumDescLb = GetTTFLabelWrap(getlocal("activity_republicHui_pieceNum"),27,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    pieceNumDescLb:setAnchorPoint(ccp(0.5,0.5))
    pieceNumDescLb:setPosition(ccp(posX,descBg:getContentSize().height-50))
    pieceNumDescLb:setColor(G_ColorGreen)
    descBg:addChild(pieceNumDescLb)

    self.hadPieceNum = acRepublicHuiVoApi:getHadPieceNum()

    self.pieceNumLb=GetTTFLabel(getlocal("scheduleChapter",{self.hadPieceNum,self.needPieceNum}),27)
    self.pieceNumLb:setAnchorPoint(ccp(0.5,0.5))
    self.pieceNumLb:setPosition(ccp(posX,descBg:getContentSize().height/2+10))
    descBg:addChild(self.pieceNumLb)
    self.pieceNumLb:setColor(G_ColorYellow)

    local function onClickCompose()
		local function callback()
			self:refresh()
            eventDispatcher:dispatchEvent("tank.showToWarehouse")--得到新船进入码头/地库时，码头/地库播放动画
		end
		acRepublicHuiVoApi:compose(callback)
	end
	self.composeItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickCompose,nil,getlocal("compose"),25)
	self.composeItem:setAnchorPoint(ccp(0,0))
	if acRepublicHuiVoApi:canComposeTank()==false then
		self.composeItem:setEnabled(false)
	else
		self.composeItem:setEnabled(true)
	end
	local composeBtn=CCMenu:createWithItem(self.composeItem)
	composeBtn:setTouchPriority(-(self.layerNum-1)*20-5)
	composeBtn:setAnchorPoint(ccp(0.5,0))
	composeBtn:setPosition(ccp(posX-80,10))
	descBg:addChild(composeBtn)

end



function acRepublicHuiDialogForKo:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-40,720)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local iconWidth=110
        local iconHeight=136
        local wSpace=10
		local hSpace=-10
		local xSpace=30*4
		local ySpace=30*3+150
        self.flickerPosition=acRepublicHuiVoApi:getflickerPosition()

        local rewardCfg = acRepublicHuiVoApi:getRouletteCfg()
		if rewardCfg ~= nil then
            local index =1
		    for k,v in pairs(rewardCfg) do
                local item = {}
                local icon, iconScale
                if v then
                    for m,n in pairs(v) do
                        if m~=nil and n~=nil then
                            local key,type1,num=m,k,n
                            if type(n)=="table" then
                                for i,j in pairs(n) do
                                    if i=="index" then
                                        index=j
                                    else
                                        key=i
                                        num=j
                                    end
                                    
                                end
                            end

                            if k=="mm" then
                                local pCfg = activityCfg.republicHui[key]
                                item = {type="mm",key=key,name = getlocal(pCfg.name), pic= pCfg.icon, num = num, desc = pCfg.des,index=index}
                            else
                                local name,pic,desc,id,noUseIdx,eType,equipId=getItem(key,type1)
                                item={name=name,num=num,pic=pic,desc=desc,id=id,type=k,index=index,key=key,eType=eType,equipId=equipId}
                            end
                    
                           
                            icon,iconScale= G_getItemIcon(item, 100, true, self.layerNum)
                            if icon and item and item.num then
                                local function nilFun(hd,fn,idx)
                                end
                                local bkgSp = LuaCCSprite:createWithSpriteFrameName("shipBkg.png", nilFun)
                                bkgSp:setAnchorPoint(ccp(0.5,0.5))
                                cell:addChild(bkgSp)

                                icon:ignoreAnchorPointForPosition(false)
                                icon:setAnchorPoint(ccp(0.5,0.5))
                                icon:setIsSallow(false)
                                print("false--------123")
                                icon:setTouchPriority(-(self.layerNum-1)*20-3)
                                cell:addChild(icon,1)

                                local numLabel=GetTTFLabel("x"..item.num,25)
                                numLabel:setAnchorPoint(ccp(1,0))
                                numLabel:setPosition(icon:getContentSize().width-10,0)
                                icon:addChild(numLabel,1)
                                numLabel:setScaleX(1/iconScale)
                                numLabel:setScaleY(1/iconScale)

                                local maskSp = LuaCCSprite:createWithSpriteFrameName("ship_"..index..".png", nilFun)
                                maskSp:setTouchPriority(-(self.layerNum-1)*20-4)
                                maskSp:setAnchorPoint(ccp(0.5,0.5))
                                cell:addChild(maskSp,2)
                                self.maskList[index] = maskSp;
                                self.bkgList[index] = bkgSp

                                self.rewardIconList[index]=icon
                                self.rewardList[index]=item
                                if(index<5)then
                                    icon:setPosition(ccp((iconWidth+wSpace)*(index-1)+xSpace,(iconHeight+hSpace)*3+hSpace+ySpace))
                                elseif(index<9)then
                                    icon:setPosition(ccp((iconWidth+wSpace)*(8-index)+xSpace,(iconHeight+hSpace)*2+hSpace+ySpace+5))
                                elseif(index<13)then
                                    icon:setPosition(ccp((iconWidth+wSpace)*(index-9)+xSpace,(iconHeight+hSpace)*1+hSpace+ySpace+10))
                                end
                                bkgSp:setPosition(ccp(icon:getPositionX(), icon:getPositionY()))
                                maskSp:setPosition(ccp(icon:getPositionX(), icon:getPositionY()))
                                -- if index==self.flickerPosition then
                                --     self:showFlicker(index)
                                -- end
                            end
                           
                        end
                    end
                    
                end
                
               
                
            end

		end
        if self.dice1Num==nil and self.dice2Num==nil then
            self.dice1Num,self.dice2Num = acRepublicHuiVoApi:getDiceNum()
        end

        local vo=acRepublicHuiVoApi:getAcVo()

            local free=0                            --是否是第一次免费
            if acRepublicHuiVoApi:isRouletteToday()==true then
                free=1
            end
            local gemCost=acRepublicHuiVoApi:getLotteryCommonCost()--cfg.serverreward.gemCost
            local oneGems=gemCost               --一次抽奖需要金币
            local tenGems=acRepublicHuiVoApi:getLotterySuperCost()          --十次抽奖需要金币

             local leftPosX=self.bgLayer:getContentSize().width/2-170
            local rightPosX=self.bgLayer:getContentSize().width/2+130

            local lbY=120
            self.goldSp1=CCSprite:createWithSpriteFrameName("Ticket.png")
            self.goldSp1:setAnchorPoint(ccp(1,0.5))
            self.goldSp1:setPosition(ccp(leftPosX-10,lbY))
            cell:addChild(self.goldSp1)
            self.goldSp1:setScale(0.5)

            self.gemsLabel1=GetTTFLabel(oneGems,25)
            self.gemsLabel1:setAnchorPoint(ccp(0,0.5))
            self.gemsLabel1:setPosition(ccp(leftPosX,lbY))
            cell:addChild(self.gemsLabel1,1)

            local goldSp2=CCSprite:createWithSpriteFrameName("Ticket.png")
            goldSp2:setAnchorPoint(ccp(1,0.5))
            goldSp2:setPosition(ccp(rightPosX-10,lbY))
            cell:addChild(goldSp2)
            goldSp2:setScale(0.5)

            local gemsLabel2=GetTTFLabel(tenGems,25)
            gemsLabel2:setAnchorPoint(ccp(0,0.5))
            gemsLabel2:setPosition(ccp(rightPosX,lbY))
            cell:addChild(gemsLabel2,1)
            local function btnCallback(tag,object)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end 

                PlayEffect(audioCfg.mouseClick)
                self.tag=tag
                if acRepublicHuiVoApi:isRouletteToday()==true then
                    free=1
                end
                self.flickerPosition=acRepublicHuiVoApi:getflickerPosition()
                if self.rewardIconList and SizeOfTable(self.rewardIconList)>0 then
                    for k,v in pairs(self.rewardIconList) do
                        if k and v then
                            self:hideFlicker(k)
                        end
                    end
                end
                --self.tv:reloadData()
                

                local function lotteryCallback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData.data==nil then
                            do return end
                        end
                        if sData.numTab and type(sData.numTab)=="table" and sData.numTab[1]~=nil and sData.numTab[2]~=nil
                            then

                            self.dice1Num,self.dice2Num=sData.numTab[1],sData.numTab[2]
                        end
                        local rowNum = self.dice1Num+self.dice2Num
                        self.reward={}
                        if tag==1 then
                            if free==1 then
                                playerVoApi:setValue("gems",playerVoApi:getGems()-oneGems)
                            end
                            if (rowNum+self.flickerPosition)>12 then 
                                table.insert(self.reward,self.rewardList[(rowNum+self.flickerPosition)-12])
                            else
                                table.insert(self.reward,self.rewardList[rowNum+self.flickerPosition])
                            end
                        elseif tag==2 then
                            playerVoApi:setValue("gems",playerVoApi:getGems()-tenGems)
                            for i=(self.flickerPosition+1),(self.flickerPosition+rowNum) do
                                local pos = i
                                if pos >12 then
                                    pos = pos-12
                                end
                                table.insert(self.reward,self.rewardList[pos])
                            end
                        end

                       for k,v in pairs(self.reward) do
                            if v.type=="mm" then
                                acRepublicHuiVoApi:updatePartNum(v.num,v.key)
                            else
                                 G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),nil,true)
                            end
                        end
                        if free==0 and sData.ts then
                            acRepublicHuiVoApi:setLastListTime(sData.ts)
                            self.isToday=acRepublicHuiVoApi:isRouletteToday()
                        end
                        if sData.location then 
                            acRepublicHuiVoApi:setflickerPosition(sData.location)
                        end
                        self.flickerPlay=true
                        self:play()
                        self.btnShow=false
                        if self.btnShow==false then
                            self.lotteryOneBtn:setEnabled(false)
                            self.lotteryTenBtn:setEnabled(false)
                        end
                        if free==0 then
                            self.goldSp1:setVisible(true)
                            self.gemsLabel1:setString(oneGems)
                            self.gemsLabel1:setPosition(leftPosX,lbY)
                        end

                    end

                   
                end

                if tag==1 and free==0 then
                    socketHelper:activityRepublicHuiReward((tag-1),lotteryCallback)
                else
                    if self.isLottery==true then
                        do return end
                    end
                    self.isLottery=true
                    local needPro
                    if tag==1 then
                        needPro=oneGems
                    else
                        needPro=tenGems
                    end
                    local function cancleCallBack( ... )
                        self.isLottery=false
                    end
                    local function touchBuy( ... )
                        if tag==1 then
                            if free==1 and playerVoApi:getGems()<oneGems then
                                self.isLottery=false
                                GemsNotEnoughDialog(nil,nil,oneGems-playerVoApi:getGems(),self.layerNum+1,oneGems)
                                do return end
                            end
                            
                        elseif tag==2 then
                            if playerVoApi:getGems()<tenGems then
                                self.isLottery=false
                                GemsNotEnoughDialog(nil,nil,tenGems-playerVoApi:getGems(),self.layerNum+1,tenGems)
                                do return end
                            end
                    
                         end
                        socketHelper:activityRepublicHuiReward((tag-1),lotteryCallback)
                    end 

                    local smallD=smallDialog:new()
                    smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("activity_republicHui_notEnough",{needPro,needPro,getlocal("activity_republicHui_propName")}),nil,self.layerNum+1,nil,nil,cancleCallBack)
                end
                
                
                
            end


           
            local btnY=40
            self.lotteryOneBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",btnCallback,1,getlocal("activity_republicHui_commonBtn"),25)
            self.lotteryOneBtn:setAnchorPoint(ccp(0.5,0.5))
            local lotteryMenu=CCMenu:createWithItem(self.lotteryOneBtn)
            lotteryMenu:setPosition(ccp(leftPosX,btnY))
            lotteryMenu:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(lotteryMenu,2)

            self.lotteryTenBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",btnCallback,2,getlocal("activity_republicHui_superBtn"),25)
            self.lotteryTenBtn:setAnchorPoint(ccp(0.5,0.5))
            local lotteryMenu1=CCMenu:createWithItem(self.lotteryTenBtn)
            lotteryMenu1:setPosition(ccp(rightPosX,btnY))
            lotteryMenu1:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(lotteryMenu1,2)

            if free==0 then
                self.goldSp1:setVisible(false)
                self.lotteryTenBtn:setEnabled(false)
                self.gemsLabel1:setString(getlocal("daily_lotto_tip_2"))
                self.gemsLabel1:setPosition(leftPosX-25,lbY)
            else
                self.goldSp1:setVisible(true)
                self.lotteryTenBtn:setEnabled(true)
                self.gemsLabel1:setString(oneGems)
                self.gemsLabel1:setPosition(leftPosX,lbY)
            end
            if self.btnShow==false then
                self.lotteryOneBtn:setEnabled(false)
                self.lotteryTenBtn:setEnabled(false)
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
function acRepublicHuiDialogForKo:play()
    self.tickInterval=120
    self.tickConst=120
    self.haloPos=self.flickerPosition
    self.rowNum=self.dice1Num+self.dice2Num
end

function acRepublicHuiDialogForKo:turn1(sp, fun)
    local orbitCamera=CCOrbitCamera:create(0.2,1,0,-90,90,0,0)
    orbitCamera = orbitCamera:reverse()
    local acArr=CCArray:create()
    acArr:addObject(orbitCamera)
    if(fun ~= nil) then
        local callFunc=CCCallFunc:create(fun)
        acArr:addObject(callFunc)
    end
    local seq=CCSequence:create(acArr)
    sp:runAction(seq)
    sp:setIsSallow(false)
end

function acRepublicHuiDialogForKo:turn2(sp)
    local orbitCamera=CCOrbitCamera:create(0.2,1,0,0,-90,0,0)
    orbitCamera = orbitCamera:reverse()
    local acArr=CCArray:create()
    acArr:addObject(orbitCamera)
    local seq=CCSequence:create(acArr)
    sp:runAction(seq)
    sp:setIsSallow(true)
end

function acRepublicHuiDialogForKo:fastTick()
    if self.flickerPlay==true then
        if self.rowNum==nil or (self.rowNum and self.rowNum<=0) then
            do return end
        end
        self.tickInterval=self.tickInterval-1
        if(self.quick==true or self.tickInterval<=0)then
            self.tickInterval=self.tickConst
            self.rowNum= self.rowNum-1
            self.haloPos=self.haloPos+1
            local pos = self.haloPos
            if(pos>12)then
                pos=pos-12
            end
            --快进的话
            if(self.quick == true) then
                if(self.tag==1) then
                    if self.rowNum==0 then
                        if self and self.flickerList then
                            for k,v in pairs(self.flickerList) do
                                v:setVisible(false)
                            end
                        end
                        self:showFlicker(pos);
                        self.flickerPlay=false
                        self:playEndEffect()
                    end
                elseif(self.tag==2) then
                    if self.rowNum==0 then
                        self.flickerPlay=false
                        self:playEndEffect()
                    end
                    self:showFlicker(pos);
                end
            else
                self:showFlicker(pos)
                if self.tag ==1 then
                    self:showIcon(pos)
                    local function callFun()
                        if self.rowNum==0 and self.quick==false then
                            self.flickerPlay=false
                            self:playEndEffect()
                        else
                            self:hideFlicker(pos)
                        end
                    end
                    local callFunc=CCCallFuncN:create(callFun)
                    local delay=CCDelayTime:create(0.5)
                    local acArr=CCArray:create()
                    acArr:addObject(delay)
                    acArr:addObject(callFunc)
                    local seq=CCSequence:create(acArr)
                    self.bgLayer:runAction(seq)
                elseif self.tag==2 then
                    self:showIcon(pos)
                    local function callFun()
                        if self.rowNum==0 and self.quick==false then
                            self.flickerPlay=false
                            self:playEndEffect()
                        end
                    end
                    local callFunc=CCCallFuncN:create(callFun)
                    local delay=CCDelayTime:create(0.5)
                    local acArr=CCArray:create()
                    acArr:addObject(delay)
                    acArr:addObject(callFunc)
                    local seq=CCSequence:create(acArr)
                    self.bgLayer:runAction(seq)
                end
            end
        end
    end
end
function acRepublicHuiDialogForKo:playEndEffect( ... )
    self.flickerPosition = acRepublicHuiVoApi:getflickerPosition()
    local partTable={}
    if self.reward and SizeOfTable(self.reward)>0 then
        G_showRewardTip(self.reward)
        for k,v in pairs(self.reward) do
            if v.type=="mm" then
                partTable[k]=v
            end
        end
    end

    for k,v in pairs(partTable) do
        if v then
            local pieceSp=CCSprite:createWithSpriteFrameName("BattleParts1.png")
            local icon = self.rewardIconList[v.index]
            pieceSp:setAnchorPoint(ccp(0.5,0.5))
            pieceSp:setPosition(ccp(icon:getPositionX()+50,icon:getPositionY()+50))
            self.bgLayer:addChild(pieceSp,1000)

            local function playEndCallback1()
                pieceSp:removeFromParentAndCleanup(true)
                pieceSp=nil
                self:refresh()

            end
            local callFunc=CCCallFuncN:create(playEndCallback1)

            local function hideLight()
            end
            local callFunc1=CCCallFuncN:create(hideLight)

            local delay=CCDelayTime:create(0.5)
            local mvTo0=CCMoveTo:create(0.5,ccp(self.bgLayer:getContentSize().width-100,G_VisibleSize.height-270))
            local scaleTo=CCScaleTo:create(0.2,2)
            local scaleTo1=CCScaleTo:create(0.3,0.2)

            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(callFunc1)
            acArr:addObject(mvTo0)

            acArr:addObject(scaleTo)
            acArr:addObject(scaleTo1)
            acArr:addObject(callFunc)
            local seq=CCSequence:create(acArr)
            pieceSp:runAction(seq)
        end
    end
    self.isLottery=false
    self.btnShow=true
    if self.btnShow==true then
        for m,n in pairs(self.maskList) do
            self:showIcon(m)
        end
        self.quick = false
        self.lotteryOneBtn:setEnabled(true)
        self.lotteryTenBtn:setEnabled(true)
    end
end

function acRepublicHuiDialogForKo:showFlicker(i)
    if newGuidMgr:isNewGuiding() then
        do return end
    end
    local icon = self.rewardIconList[i]
    if icon then
        local iconSize=100
        local flicker = icon:getChildByTag(501)
        if flicker==nil then
            local pzFrameName="RotatingEffect1.png"
            flicker=CCSprite:createWithSpriteFrameName(pzFrameName)
            local m_iconScaleX=(iconSize+8)/flicker:getContentSize().width
            local m_iconScaleY=(iconSize+8)/flicker:getContentSize().height
            local pzArr=CCArray:create()
            for kk=1,20 do
                local nameStr="RotatingEffect"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr:addObject(frame)
            end
            local animation=CCAnimation:createWithSpriteFrames(pzArr)
            animation:setDelayPerUnit(0.1)
            local animate=CCAnimate:create(animation)
            flicker:setAnchorPoint(ccp(0.5,0.5))
            flicker:setScaleX(m_iconScaleX)
            flicker:setScaleY(m_iconScaleY)
            flicker:setPosition(ccp(icon:getContentSize().width/2,icon:getContentSize().height/2))
            icon:addChild(flicker,501)
            local repeatForever=CCRepeatForever:create(animate)
            flicker:runAction(repeatForever)
            -- flicker=G_addRectFlicker(icon,m_iconScaleX,m_iconScaleY)
            self.flickerList[i]=flicker
        else
            flicker:setPosition(ccp(icon:getContentSize().width/2,icon:getContentSize().height/2))
            if flicker:isVisible()==false then
                flicker:setVisible(true)
                local pzArr=CCArray:create()
                for kk=1,20 do
                    local nameStr="RotatingEffect"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    pzArr:addObject(frame)
                end
                local animation=CCAnimation:createWithSpriteFrames(pzArr)
                animation:setDelayPerUnit(0.1)
                local animate=CCAnimate:create(animation)
                local repeatForever=CCRepeatForever:create(animate)
                flicker:runAction(repeatForever)
            end
        end
    end
end
function acRepublicHuiDialogForKo:hideFlicker(i)
	if self and self.flickerList then
        for k,v in pairs(self.flickerList) do
            if k==i and v then 
                local sp = tolua.cast(v,"CCSprite")
                if sp then
                    sp:setVisible(false)
                end
            end
        end
    end

    local fkg = self.maskList[i]
    local icon = self.rewardIconList[i]
    local bkg = self.bkgList[i]
    -- if(fkg:isVisible() == true) then
    --    do return end
    -- end
    local function onFlipHandler2()
        fkg:setVisible(true)
        icon:setVisible(false)
        bkg:setVisible(false)
        self:turn2(fkg)
    end
    fkg:setVisible(false)
    icon:setVisible(true)
    bkg:setVisible(true)
    self:turn1(icon, onFlipHandler2)
    self:turn1(bkg, nil)
end

function acRepublicHuiDialogForKo:showIcon(i)
    local fkg = self.maskList[i]
    local icon = self.rewardIconList[i]
    local bkg = self.bkgList[i]
    -- if(fkg:isVisible() == false) then
    --    do return end
    -- end
    local function onFlipHandler2()
        fkg:setVisible(false)
        icon:setVisible(true)
        bkg:setVisible(true)
        self:turn2(icon)
        self:turn2(bkg)
    end
    fkg:setVisible(true)
    icon:setVisible(false)
    bkg:setVisible(false)
    self:turn1(fkg, onFlipHandler2)
end


function acRepublicHuiDialogForKo:refresh( ... )
	self.hadPieceNum = acRepublicHuiVoApi:getHadPieceNum()
    if self.pieceNumLb then
    	self.pieceNumLb:setString(getlocal("scheduleChapter",{self.hadPieceNum,self.needPieceNum}))
    end
    if acRepublicHuiVoApi:canComposeTank()==false then
		self.composeItem:setEnabled(false)
	else
		self.composeItem:setEnabled(true)
	end
end

function acRepublicHuiDialogForKo:tick()
    local vo=acRepublicHuiVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end
    local today=acRepublicHuiVoApi:isRouletteToday()
    if self.isToday~=today then
        self.isToday=today
        self.tv:reloadData()
    end
end

function acRepublicHuiDialogForKo:dispose()
    self.rewardIconList={}
    self.rewardList={}
    self.flickerList={}
    self.isToday=nil
    self.flickerPlay=false
    self.btnShow=true
    self.isLottery=false
end

