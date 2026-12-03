localWarDetailDialogTab2={}

function localWarDetailDialogTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.bgLayer=nil
    self.layerNum=nil
    self.height = 140

    return nc
end

function localWarDetailDialogTab2:init(layerNum,parent,addH)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function localWarDetailDialogTab2:initTableView()
    local jpgBkg=G_addSp_noPlist(self.bgLayer, "public/allianceWarNew/allianceWarNew_infoBkg.jpg", ccp(G_SW*0.5,G_SH-80), {anchorCcp=ccp(0.5,1), childNum=0})
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-100), 1, "local_war_reward_tip_new", {anchorCcp = ccp(1, 1)})

    local sy=G_getPy(jpgBkg)-G_getH(jpgBkg)
    local titleBg1 = G_addSp(self.bgLayer, ccp(G_SW*0.5,sy), "allianceWarNew_info_cellBkg1.png", {anchorCcp=ccp(0.5,1), chilNum=0} )
    G_addLb(titleBg1,ccp(G_SW*0.5,G_getH(titleBg1)-25), getlocal("allianceWar2_reward1_title",{getlocal("local_war_name_title")}), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})

    local awardTb2=FormatItem(localWarCfg.winreward.reward,nil,true)
    local num2=SizeOfTable(awardTb2)
    G_addRewardListTableView(titleBg1,CCSizeMake(G_getW(titleBg1)-30, 100),ccp(15, 50),self.layerNum,awardTb2,{isShowFDJ=true,isShowNum=true,cellWidth=120,itemSpace=30})
    
    local orangeH=G_getPy(titleBg1)-G_getH(titleBg1)+20
    local titleBg2 = G_addSp(self.bgLayer, ccp(G_SW*0.5,orangeH), "allianceWarNew_info_cellBkg2.png", {anchorCcp=ccp(0.5,1), chilNum=0} )
    G_addLb(titleBg2,ccp(G_SW*0.5,G_getH(titleBg2)-25), getlocal("allianceWar2_reward2_title",{getlocal("local_war_name_title")}), 22, {anchorCcp=ccp(0.5, 0.5)})

    local function callback( ... )
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callback)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_getPy(titleBg2) - 126),nil)
    self.tv:setPosition(ccp(0,66))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(self.tv,3)
    self.tv:setMaxDisToBottomOrTop(120)

    local rewardDes=getlocal("local_war_reward_notion",{getlocal("email_email")})
    if base.rewardcenter==1 then
        rewardDes=getlocal("local_war_reward_notion",{getlocal("rewardCenterTitle")})
    end
    self.rewardLb=G_addWrapLb(self.bgLayer,ccp(20, 35), rewardDes, G_getLS(20,18), 600, {anchorCcp=ccp(0, 0.5), fColor=ccc3(227,139,105), lbType="center"})
end

function localWarDetailDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(localWarCfg.task)
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW,self.height)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cbk = G_addScale9Sp(cell, ccp(20,self.height), "allianceWarNew_cellBkg2.png", CCRect(14,14,1,1), CCSizeMake(G_SW-40,135), {anchorCcp=ccp(0,1), chilNum=1} )

        local tid="t" .. (idx+1)
        local reward=localWarCfg.taskreward[tid][1]
        local rewardItem=FormatItem(reward)

        local titleBkg=G_addSp(cbk, ccp(0, G_getH(cbk)), "allianceWarNew_cellTitleBkg2.png", {anchorCcp=ccp(0,1)})

        for k,v in pairs(rewardItem) do
            local iconSp,scale=G_getItemIcon(v,80,true,self.layerNum+1,nil,self.tv)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
            iconSp:setAnchorPoint(ccp(0,0))
            iconSp:setPosition(20+(k-1)*100,15)
            cbk:addChild(iconSp)

            local numLabel=GetTTFLabel("x"..v.num,G_t11)
            numLabel:setAnchorPoint(ccp(1,0))
            numLabel:setPosition(iconSp:getContentSize().width-5, 5)
            numLabel:setScale(1/scale)
            iconSp:addChild(numLabel,1)
        end
        

        local haveNum=0
        local haveTask=localWarVoApi:getTask() or {}
        if haveTask and haveTask[tid] then
            haveNum=haveTask[tid] or 0
        end
        
        local desStr=getlocal("allianceWar2_" .. localWarCfg.task[tid][2],{localWarCfg.task[tid][1]}).."("..haveNum.."/"..localWarCfg.task[tid][1]..")"
        local desLb=G_addWrapLb(titleBkg,ccp(10,G_getH(titleBkg)*0.5), desStr, 20, G_SW-20, {anchorCcp=ccp(0, 0.5)})

        
        
        -- local pressStr=""
        -- local color=G_ColorWhite

        --     local flag=false
        --     if tid=="t7" or tid=="t8" or tid=="t9" then
        --         if haveNum and haveNum>0 and haveNum<=localWarCfg.task[tid][1] then
        --             flag=true
        --         end
        --     elseif haveNum and haveNum>=localWarCfg.task[tid][1] then
        --         flag=true
        --     end
            
        --     if tid=="t7" or tid=="t8" or tid=="t9" then
        --         local status=localWarVoApi:checkStatus()
        --         if status>=30 and flag then
        --             pressStr=getlocal("activity_wanshengjiedazuozhan_complete")
        --             color=G_ColorGreen
        --         else
        --             pressStr=getlocal("local_war_incomplete")
        --         end
        --     else
        --         if flag then
        --             pressStr=getlocal("activity_wanshengjiedazuozhan_complete")
        --             color=G_ColorGreen
        --         else
        --             pressStr=getlocal("allianceWar2_nowComplection",{haveNum})
        --         end
        --     end
        -- -- end
        
        -- local progressLb=GetTTFLabelWrap(pressStr,G_t6,CCSizeMake(addHs,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        -- progressLb:setAnchorPoint(ccp(0,0.5))
        -- progressLb:setPosition(ccp(140,self.height/4))
        -- progressLb:setColor(color)
        -- cell:addChild(progressLb)
        
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end


function localWarDetailDialogTab2:refresh()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function localWarDetailDialogTab2:tick()
end

function localWarDetailDialogTab2:dispose()
end