localWarReportDialogTab2={}

function localWarReportDialogTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.cellHeight=165

    return nc
end

function localWarReportDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initLayer()
    return self.bgLayer
end

function localWarReportDialogTab2:initLayer()
    G_addWrapLb(self.bgLayer, ccp(20, 25), getlocal("local_war_report_max_num",{localWarCfg.reportMaxNum}), G_getLS(20,18), 600, {anchorCcp=ccp(0, 0.5), fColor=G_ColorOrange, lbType="center"})
    self:initTableView()
end

function localWarReportDialogTab2:initTableView()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH-160-50),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,50))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    local list=localWarVoApi:getReportList(2)
    if list and SizeOfTable(list)>0 then
    else
        G_addWrapLb(self.bgLayer, ccp(20, G_SH*0.5), getlocal("local_war_alliance_no_report"), G_getLS(20,18), 600, {anchorCcp=ccp(0, 0.5), lbType="center"})
    end
end

function localWarReportDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local reportList=localWarVoApi:getReportList(2)
        return SizeOfTable(reportList)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(G_SW,self.cellHeight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(40, 40, 10, 10);
        local capInSetNew=CCRect(20, 20, 10, 10)
        local backSprie
        
        local function cellClick1(hd,fn,idx)
        end
        backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("localWarNew_reportCellBkg.png",capInSetNew,cellClick1)
        backSprie:setContentSize(CCSizeMake(622, 159))
        backSprie:setAnchorPoint(ccp(0.5,1))
        backSprie:setPosition(G_SW*0.5,self.cellHeight)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(backSprie,1)
        
        local reportList=localWarVoApi:getReportList(2)
        local report=reportList[idx+1] or {}
        local id=report.id
        local buildType=report.buildType
        local buildName=getlocal("local_war_cityName_"..buildType)
        local timeStr=G_getDataTimeStr(report.time)
        local attackName=report.attackName
        local defenceName=report.defenceName
        local attackAName=report.attackAName
        local defenceAName=report.defenceAName
        -- local buffIndex=report.buffIndex
        -- local buffStr="buff效果"..buffIndex
        local isAttack=report.isAttack
        local isVictory=report.isVictory
        local isOccupied=report.isOccupied
        local reportType=0
        if isVictory==1 then
            if isOccupied==1 then
                reportType=2
            else
                reportType=1
            end
        else
            if isOccupied==1 then
                reportType=4
            else
                reportType=3
            end
        end

        local icon = G_addSp(backSprie, ccp(20,20), localWarMapCfg.cityCfg[buildType].icon, {anchorCcp=ccp(0,0)})
        if G_getW(icon)>120 then
            icon:setScale(120/G_getW(icon))
        end
        G_addLb(backSprie, ccp(10, G_getH(backSprie)-16), buildName, G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
        G_addLb(backSprie, ccp(G_getW(backSprie)-10, G_getH(backSprie)-20), timeStr, G_getLS(20,18), {anchorCcp=ccp(1, 0.5)})

        local attAllName=attackName
        if attackAName and attackAName~="" then
            attAllName=getlocal("local_war_time",{attackAName,attackName})
        end
        local defAllName=defenceName
        if defenceAName and defenceAName~="" then
            defAllName=getlocal("local_war_time",{defenceAName,defenceName})
        end
        local selfName=""
        local targetAllName=""
        if isAttack==1 then
            selfName=attackName
            targetAllName=defAllName
        else
            selfName=defenceName
            targetAllName=attAllName
        end
        local rParams={}
        local color=G_ColorWhite
        local titlePic = "localWarNew_reportTitleBkgBlue.png"
        if reportType==1 then
            rParams={selfName,targetAllName}
            color=G_ownedColor
        elseif reportType==2 then
            rParams={selfName,targetAllName}
            color=G_ownedColor
        elseif reportType==3 then
            rParams={selfName,targetAllName}
            color=G_ColorRed
            titlePic = "localWarNew_reportTitleBkgRed.png"
        elseif reportType==4 then
            rParams={targetAllName,selfName}
            color=G_ColorRed
            titlePic = "localWarNew_reportTitleBkgRed.png"
        end

        G_addSp(backSprie, ccp(0,G_getH(backSprie)), titlePic, {anchorCcp=ccp(0,1), childNum=0})
        local reportDesc=getlocal("local_war_report_desc_"..reportType,rParams)
        G_addWrapLb(backSprie, ccp(168, G_getH(backSprie)*0.5-20), reportDesc, G_getLS(20,18), 280, {anchorCcp=ccp(0, 0.5), fColor=color})


        local function operateHandler(tag,object)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                end
                PlayEffect(audioCfg.mouseClick)
                
                local function getBattleReportCallback(report)
                    local islandType
                    if localWarMapCfg and localWarMapCfg.cityCfg and localWarMapCfg.cityCfg[buildType] and localWarMapCfg.cityCfg[buildType].landType then
                        islandType=localWarMapCfg.cityCfg[buildType].landType
                    end
                    if report and SizeOfTable(report)>0 then
                        local data={data={report=report},isReport=true,battleType=1}
                        if islandType then
                            data.landform={islandType,islandType}
                        end
                        if tag==11 then
                            battleScene:initData(data)
                        elseif tag==12 then
                            local content=getlocal("local_war_report_chat_prefix",{buildName})..reportDesc
                            G_sendReportChat(self.layerNum,content,report,8,islandType)
                        end
                    end
                end
                localWarVoApi:getBattleReport(1,id,getBattleReportCallback)
            end
        end

        local replayBtn=GetButtonItem("allianceWarNew_report_btn_play.png","allianceWarNew_report_btn_play.png","allianceWarNew_report_btn_play.png",operateHandler,11,nil,nil)
        local replaySpriteMenu=CCMenu:createWithItem(replayBtn)
        replaySpriteMenu:setAnchorPoint(ccp(0.5,0.5))
        replaySpriteMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        replaySpriteMenu:setPosition(G_getW(backSprie)-40, 35)
        backSprie:addChild(replaySpriteMenu,2)

        local sendBtn=GetButtonItem("allianceWarNew_report_btn_send.png","allianceWarNew_report_btn_send.png","allianceWarNew_report_btn_send.png",operateHandler,12,nil,nil)
        local sendSpriteMenu=CCMenu:createWithItem(sendBtn)
        sendSpriteMenu:setAnchorPoint(ccp(0.5,0.5))
        sendSpriteMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        sendSpriteMenu:setPosition(G_getW(backSprie)-120, 35)
        backSprie:addChild(sendSpriteMenu,2)
        
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function localWarReportDialogTab2:refresh()

end

function localWarReportDialogTab2:tick()
    
end

function localWarReportDialogTab2:dispose()
    self.bgLayer=nil
    self.layerNum=nil
    self.cellHeight=200
end
