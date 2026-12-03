tankAttackInfoDialog=commonDialog:new()

function tankAttackInfoDialog:new(tankSlotVo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.bgLayer=nil
    nc.closeBtn=nil
    nc.tv = nil
    nc.tankSlotVo=tankSlotVo
    nc.tankTb=tankSlotVo.troops
    --（lua中所有跟异星科技相关的代码都注释掉了，勿删）
    nc.isAlienMines=false--异星矿场相关，现在无用
    nc.messageTb=nil
    nc.cellHeightTb=nil
    nc.output=nil
    nc.txtSize=G_t5
    nc.resTb=nil
    return nc
end

function tankAttackInfoDialog:initTableView()

    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.panelLineBg:setVisible(false)

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-30,self.bgLayer:getContentSize().height-120),nil)
    self.tv:setPosition(ccp(15,30))
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv,2) 
end

function tankAttackInfoDialog:getCellHight(idx)
    if self.cellHeightTb==nil then
        self.cellHeightTb={}
    end
    local tankSlotVo=self.tankSlotVo   
    if self.cellHeightTb[idx]==nil then
        self.cellHeightTb[idx]=0
        if idx==1 then
            local content={}
            local strState
            local timeStr
            local fleetloadStr
            local boomStr
            if tankSlotVo.bs~=nil and tankSlotVo.isHelp==nil then
                strState=getlocal("state3")
            elseif tankSlotVo.isHelp~=nil then
                strState=getlocal("state4")

            elseif tankSlotVo.isGather==2 then
                strState=getlocal("state2")
            else
                strState=getlocal("state1")
            end
            table.insert(content,{strState,G_ColorWhite})

            local lefttime,totletime
            if self.isAlienMines==true then--异星科技相关的代码，勿删
                lefttime,totletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotIdForAlienMines(tankSlotVo.slotId)
            else
                lefttime,totletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(tankSlotVo.slotId)
            end
            local time=GetTimeStr(lefttime)
            -- if tankSlotVo.isGather==2 and tankSlotVo.bs==nil then
            --     time=GetTimeStr(lefttime)
            -- end
            timeStr=getlocal("costTime1",{time})
            table.insert(content,{timeStr,G_ColorWhite})

            local temTb={}
            for k,v in pairs(self.tankTb) do
                if v[1]~=nil then
                    local slotId=tonumber(RemoveFirstChar(v[1]))
                    temTb[k]={slotId,v[2]}
                end
            end
                
            local fleetload=FormatNumber(tankVoApi:getAttackTanksCarryResource(temTb))
            if base.allianceDomainSwitch==1 and tankSlotVo.type==9 and tankSlotVo.maxRes then
                for k,v in pairs(tankSlotVo.maxRes) do
                    fleetload = FormatNumber(v)
                end
            end
            fleetloadStr=getlocal("limitLoad",{fleetload})
            table.insert(content,{fleetloadStr,G_ColorWhite})
            

            for k,v in pairs(content) do
                if content[k]~=nil and content[k]~="" then
                    local contentMsg=content[k]
                    local message=""
                    if type(contentMsg)=="table" then
                        message=contentMsg[1]
                    else
                        message=contentMsg
                    end
                    local contentLb
                    contentLb=GetTTFLabelWrap(message,self.txtSize,CCSizeMake(25*22,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    contentLb:setAnchorPoint(ccp(0,1))
                    self.cellHeightTb[idx]=self.cellHeightTb[idx]+contentLb:getContentSize().height
                end
            end
            self.messageTb=content
        elseif idx==2 then
            if (self.isAlienMines and self.isAlienMines==true) then--异星科技相关的代码，勿删
                self.cellHeightTb[idx]=650
            else
                local nowRes,maxRes=attackTankSoltVoApi:getLeftResAndTotalResBySlotId(tankSlotVo.slotId)
                if nowRes==nil then
                    self.cellHeightTb[idx]=0
                    return self.cellHeightTb[idx]
                end
                local lefttime,totletime
                if self.isAlienMines==true then
                    lefttime,totletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotIdForAlienMines(tankSlotVo.slotId)
                else
                    lefttime,totletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(tankSlotVo.slotId)
                end
                local resCount=0
                local gemsCount=0
                local goldMineLv=0
                if tankSlotVo.goldMine and tankSlotVo.goldMine[3] then
                    goldMineLv=tankSlotVo.goldMine[3]
                end
                if goldMineLv>0 and tankSlotVo.goldMine then
                  
                    if tankSlotVo.bs~=nil then
                        gemsCount=tankSlotVo.gems
                    else
                        gemsCount=tankSlotVo.gems
                        if tankSlotVo.gts1 then
                            if tonumber(tankSlotVo.gts1)>tonumber(tankSlotVo.goldMine[2]) then
                                tankSlotVo.gts1=tonumber(tankSlotVo.goldMine[2])
                            end
                            local gatherTime=tonumber(base.serverTime-tonumber(tankSlotVo.gts1))
                            gemsCount=goldMineVoApi:getGatherGemsCount(gatherTime)+gemsCount
                        end
                    end
                end

                local allianceSeaCoinNum = 0
                if base.allianceDomainSwitch==1 and tankSlotVo.gts1 then
                    local collectSpeed = allianceCity.collectg1
                    tankSlotVo.gts1 = tonumber(tankSlotVo.gts1)
                    local startTime = G_getWeeTs(tankSlotVo.gts1)
                    startTime = tankSlotVo.gts1-startTime
                    -- 双倍区间时间戳
                    local doubleTime1 = allianceCity.doubleCollect[1][1][1]*3600+allianceCity.doubleCollect[1][1][2]*60
                    local doubleTime2 = allianceCity.doubleCollect[1][2][1]*3600+allianceCity.doubleCollect[1][2][2]*60
                    local doubleTime3 = allianceCity.doubleCollect[2][1][1]*3600+allianceCity.doubleCollect[2][1][2]*60
                    local doubleTime4 = allianceCity.doubleCollect[2][2][1]*3600+allianceCity.doubleCollect[2][2][2]*60
                    local doubleTime5 = allianceCity.lossCollect[1][1]*3600+allianceCity.lossCollect[1][2]*60
                    local doubleTime6 = allianceCity.lossCollect[2][1]*3600+allianceCity.lossCollect[2][2]*60
                    -- 减半区间时间戳
                    if (startTime>=doubleTime1 and startTime<=doubleTime2) or (startTime>=doubleTime3 and startTime<=doubleTime4) then
                        collectSpeed = collectSpeed/2
                    elseif (startTime>=doubleTime5 and startTime<=doubleTime6) then
                        collectSpeed = collectSpeed*2
                    end
                    local collectTime = base.serverTime-tankSlotVo.gts1
                    allianceSeaCoinNum = math.floor(collectTime/collectSpeed)
                end

                self.output=worldBaseVoApi:getMineResContent(tankSlotVo.type,tankSlotVo.level,tankSlotVo.heatLv,goldMineLv,nil,tankSlotVo)
                if self.output then
                    self.resTb={}
                    for k,v in pairs(self.output) do
                        local count=0
                        if v.type=="u" then
                            if v.key=="gems" then
                                count=gemsCount
                            else
                                count=nowRes
                            end
                        elseif v.type=="r" then   --异星矿产相关资源
                            count=attackTankSoltVoApi:getAlienResBySlot(tankSlotVo,nowRes,v.key,v.rate)
                        elseif v.type=="ad" then
                            count=nowRes
                            if v.key=="g1" then
                                count = allianceSeaCoinNum
                            end
                        elseif v.type=="uniformTech" then
                            count=attackTankSoltVoApi:getAlienResBySlot(tankSlotVo,nowRes,v.key,v.rate)
                            if v.maxCount then
                                count = math.min(count, v.maxCount)
                            end
                        end
                        if self.resTb[v.type]==nil then
                            self.resTb[v.type]={}
                        end
                        if count and tonumber(count)>0 then
                            self.resTb[v.type][v.key]=tonumber(count)
                            resCount=resCount+1
                        end
                    end
          
                end
                local addHeight=0
                if resCount%2==0 then
                    addHeight=(resCount/2)*40
                else
                    addHeight=(resCount/2+1)*40
                end
                addHeight=addHeight
                if resCount>0 then
                    self.cellHeightTb[idx]=addHeight+50
                else
                    self.cellHeightTb[idx]=0
                end
            end
        elseif idx==3 then
            self.cellHeightTb[idx]=650
        end
    end
    return self.cellHeightTb[idx]
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function tankAttackInfoDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if (self.isAlienMines and self.isAlienMines==true) then--异星科技相关的代码，勿删
            return 2
        end
        return 3
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        local width=self.bgLayer:getContentSize().width
        local height=self:getCellHight(idx+1)+10
        tmpSize=CCSizeMake(width,height)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        if idx==0 then
            if self.messageTb then
                local contentLbHight=0
                local content=self.messageTb
                for k,v in pairs(content) do
                    if content[k]~=nil and content[k]~="" then
                        local contentMsg=content[k]
                        local message=""
                        local color
                        if type(contentMsg)=="table" then
                            message=contentMsg[1]
                            color=contentMsg[2]
                        else
                            message=contentMsg
                        end
                        local contentLb
                        local contentLb=GetTTFLabelWrap(message,self.txtSize,CCSizeMake(25*22,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                        contentLb:setAnchorPoint(ccp(0,1))
                        if contentLbHight==0 then
                            contentLbHight=self.cellHeightTb[idx+1]
                        end
                        contentLb:setPosition(ccp(30,contentLbHight))
                        contentLbHight=contentLbHight-contentLb:getContentSize().height
                        cell:addChild(contentLb,1)
                        if color~=nil then
                            -- contentLb:setColor(color)
                        end
                    end
                end
            end
        elseif idx==1 and (self.isAlienMines==nil or self.isAlienMines==false) then--异星科技相关的代码，勿删
            local resCount=0
            if self.output then
                for k,v in pairs(self.output) do
                    local count=self.resTb[v.type][v.key]
                    if count and tonumber(count)>0 then
                        resCount=resCount+1
                    end
                end
            end
            if resCount==0 then
                return cell
            end

            local proLb=GetTTFLabelWrap(getlocal("has_gather_resource"),self.txtSize,CCSizeMake(25*22,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            proLb:setAnchorPoint(ccp(0,1))
            proLb:setPosition(ccp(30,self.cellHeightTb[idx+1]))
            cell:addChild(proLb)

            local posY=proLb:getPositionY()-60
            local function initResInfo(picName,resName,value,posX,posY,scale)
                local resSp = CCSprite:createWithSpriteFrameName(picName)
                resSp:setScale(scale)
                resSp:setPosition(ccp(posX,posY))
                cell:addChild(resSp)

                local midStr = "："
                if G_getCurChoseLanguage()=="ar" then
                    midStr = ""
                end

                local fontSize = G_getLS(22,18)

                local resNameLb=G_addWrapLb(cell, ccp(posX+30,resSp:getPositionY()), resName..midStr, fontSize, 175, {anchorCcp = ccp(0, 0.5), fColor = G_ColorWhite, lbType = "left", lbTypeV = "center"})

                local resCountLb=GetTTFLabel(FormatNumber(value),fontSize)
                resCountLb:setAnchorPoint(ccp(0,0.5))
                resCountLb:setPosition(ccp(resNameLb:getPositionX()+resNameLb:getContentSize().width,resNameLb:getPositionY()))
                cell:addChild(resCountLb)
            end

            local function showResources()
                local resIdx=0
                local posX=0
                for k,v in pairs(self.output) do
                    local count=self.resTb[v.type][v.key]
                    if count and tonumber(count)>0 then
                        resIdx=resIdx+1
                        if resIdx%2==0 then
                            posX=330
                        else
                            posX=40
                        end
                        local scale=1
                        local pic=nil
                        if v.type=="u" then
                            if v.key=="gems" then
                                pic="IconGold.png"
                            else
                                pic=worldBaseVoApi:getBaseResPicName(self.tankSlotVo.type)
                            end
                            scale=1.2
                        elseif v.type=="r" then
                            local id=RemoveFirstChar(v.key)
                            pic="alien_mines"..id.."_"..id..".png"
                            scale=1
                        elseif v.type=="uniformTech" then
                            scale=0.33
                        end
                        if pic==nil then
                            pic=v.pic
                        end
                        initResInfo(pic,v.name,count,posX,posY,scale)

                        if resIdx%2==0 then
                            posY=posY-50
                        end
                    end
                end
            end
            if resCount>0 then
                showResources()
            end
        elseif (idx==1 and self.isAlienMines and self.isAlienMines==true) or idx==2 then--异星科技相关的代码，勿删
            local rect = CCRect(0, 0, 50, 50);
            local capInSet = CCRect(20, 20, 10, 10);
            local function cellClick(hd,fn,idx)
            end
            local bgWidth = self.bgLayer:getContentSize().width-30
            local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_titleBkg.png",capInSet,cellClick)
            backSprie:ignoreAnchorPointForPosition(false)
            backSprie:setAnchorPoint(ccp(0.5,1))
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
            backSprie:setPosition(ccp(bgWidth/2,self.cellHeightTb[idx+1]))
            cell:addChild(backSprie,1)

            local titleLable = GetTTFLabel(getlocal("fleetInfoTitle2"),G_getLS(22,18))
            titleLable:setAnchorPoint(ccp(0.5,0.5))
            titleLable:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height/2));
            titleLable:setColor(G_subTitleColor)
            backSprie:addChild(titleLable,2)
            
            G_addTroopsInfoLayer(cell,self.layerNum, self.tankSlotVo, 560)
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


function tankAttackInfoDialog:dispose()
    self.bgLayer=nil
    self.closeBtn=nil

    self.tv = nil
    self.tankSlotVo=nil
    self.tankTb=nil
    self.isAlienMines=nil --异星科技相关的代码，勿删
    self.messageTb=nil
    self.cellHeightTb=nil
    self.output=nil
    self.txtSize=nil
    self.resTb=nil
    self = nil
end
