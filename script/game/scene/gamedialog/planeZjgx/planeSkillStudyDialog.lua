-- 战机革新技能研究弹板
planeSkillStudyDialog=newSmallDialog:new()

function planeSkillStudyDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function planeSkillStudyDialog:initContent()

    if self:checkCanRefresh() == false then
        do return end
    end

    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)

    self:initStudyDialog(self.dataTb.sid)
end

-- 技能图标
function planeSkillStudyDialog:getSkillIcon(parent, pos, anchorCcp, sid, touchFunc)
    local skillBgPic
    local skillCfg = planeZjgxVoApi:getNewSkillCfg()
    local sinfo,maxLv=planeZjgxVoApi:getNewSkillInfoById(sid)
    local lv=sinfo.lv or 0
    
    local stype=skillCfg.skill[sid].type --技能类型
    if stype==0 then --被动技能
        skillBgPic="plane_zjgx_skillIconFrame"
    else --主动技能
        skillBgPic="plane_zjgx_skillIconFrame1"
    end
    if lv > 0 and lv >= maxLv then
        skillBgPic=skillBgPic.."_max"
    end
    skillBgPic=skillBgPic..".png"

    local skillBg=CCSprite:createWithSpriteFrameName(skillBgPic)
    skillBg:setAnchorPoint(anchorCcp)
    skillBg:setPosition(pos)
    parent:addChild(skillBg)

    local function iconTouch()
        if touchFunc then
            PlayEffect(audioCfg.mouseClick)
            touchFunc()
        end
    end

    -- 技能图标
    local skillIcon=planeZjgxVoApi:getNewSkillIcon(sid, iconTouch)
    skillIcon:setTouchPriority(-(self.layerNum-1)*20-4)
    skillIcon:setPosition(getCenterPoint(skillBg))
    skillBg:addChild(skillIcon)

    return skillBg, skillIcon
end

-- 主体内容
function planeSkillStudyDialog:initStudyUI()
    if self.dialogBg and tolua.cast(self.dialogBg,"LuaCCScale9Sprite") then
        self.dialogBg:removeFromParentAndCleanup(true)
    end
    self.studyList=nil
    self.consumeGems=nil
    self.canSpeedTime=playerVoApi:getFreeTime()

    local skillCfg = planeZjgxVoApi:getNewSkillCfg()

    local function closeDialog()
        base:removeFromNeedRefresh(self)
        self:close()
    end
    
    local fontSize= G_getLS(18, 15) 
    local skillInfo,maxLv=planeZjgxVoApi:getNewSkillInfoById(self.sid)
    local curLevel=skillInfo.lv or 0
    local lvinfo=planeZjgxVoApi:getNewSkillCfgByLv(self.sid,curLevel+1)
    if lvinfo then
        self.bgSize=CCSizeMake(540,720)
    else
        --已研究至最大等级
        self.bgSize=CCSizeMake(540,300)
    end
    if self.bgLayer then
        self.bgLayer:setContentSize(self.bgSize)
    end

    if self.closeBtnItem then
        self.closeBtnItem:setPosition(G_getW(self.bgLayer) - 30,G_getH(self.bgLayer) - 23)
    end

    if self.titleLb then
        self.titleLb:setPosition(ccp(G_getW(self.bgLayer)/2, G_getH(self.bgLayer) - 22.5))
    end

    local dialogBg = G_addScale9Sp(self.bgLayer, ccp(self.bgSize.width/2,self.bgSize.height/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), self.bgSize, {layerNum=self.layerNum, anchorCcp=ccp(0.5,0.5), touchNum=2, opacity=0})
    self.dialogBg=dialogBg

    -- 图标背景
    local function onInfoHandler()
        PlayEffect(audioCfg.mouseClick)
        planeZjgxVoApi:showSkillDetailSD(self.layerNum+1, self.sid, getlocal("buffEffectStr"))
    end

    -- 技能图标
    local skillBg, skillIcon = self:getSkillIcon(dialogBg, ccp(30, self.bgSize.height-100), ccp(0, 0.5), self.sid, onInfoHandler)
    local bgScale = 0.8
    skillBg:setScale(bgScale)

    local infoSp=CCSprite:createWithSpriteFrameName("new_info_btn.png")
    infoSp:setScale(0.6)
    infoSp:setAnchorPoint(ccp(0,1))
    infoSp:setPosition(0,G_getH(skillBg))
    skillIcon:addChild(infoSp)

    local centerX = skillBg:getPositionX() + (G_getW(skillBg) * bgScale) * 0.5
    local lbBeginY = skillBg:getPositionY()-G_getH(skillBg)*bgScale/2

    -- 技能等级文字
    local scheduleStr=curLevel.."/"..maxLv
    local lvScheLb = G_addLb(dialogBg, ccp(centerX, lbBeginY), scheduleStr, 20, {anchorCcp=ccp(0.5, 1)})

    -- 技能图标右侧文字区域
    local descBgX = 140
    local descBgWidth = self.bgSize.width-descBgX-10
    local descBgHeight = 130
    local descBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    descBg:setContentSize(CCSizeMake(descBgWidth,descBgHeight))
    descBg:setAnchorPoint(ccp(0,1))
    descBg:setPosition(140, skillBg:getPositionY()+G_getH(skillBg)*bgScale/2)
    descBg:setOpacity(0)
    self.dialogBg:addChild(descBg)

    -- 技能名字
    local skillNameLb=GetTTFLabelWrap(planeZjgxVoApi:getNewSkillNameStr(self.sid),fontSize,CCSizeMake(G_getW(descBg) - 10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    skillNameLb:setAnchorPoint(ccp(0, 1))
    skillNameLb:setPosition(0, G_getH(descBg) - 5)
    skillNameLb:setColor(G_subTitleColor)
    descBg:addChild(skillNameLb)
    local nameLbHeight = G_getH(skillNameLb) + 20

    -- 当前等级技能信息
    local curLvStr = ""
    local desTvHeight = 45
    local descTvPos = 50
    if self.skillCfg.skill[self.sid].type==1 then
        desTvHeight = 120 - nameLbHeight
        descTvPos = 0
        curLvStr = getlocal("effect")..planeZjgxVoApi:getNewSkillDesc(self.sid,(curLevel==0) and 1 or curLevel,true)
    else
        curLvStr = getlocal("plane_skill_current_text")..planeZjgxVoApi:getNewSkillDesc(self.sid,curLevel,true)
    end
    local desTv, desLabel = G_LabelTableView(CCSizeMake(G_getW(descBg), desTvHeight), curLvStr, fontSize, kCCTextAlignmentLeft)
    desLabel:setColor(G_subTitleColor)
    descBg:addChild(desTv)
    desTv:setPosition(ccp(0, descTvPos))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(5)

    -- 下一等级技能信息
    local nextLvStr = ""
    if self.skillCfg.skill[self.sid].type~=1 and lvinfo then
        nextLvStr = getlocal("plane_skill_upgrade_text")..planeZjgxVoApi:getNewSkillDesc(self.sid,curLevel+1,true)
    end
    local desTv1, desLabel1 = G_LabelTableView(CCSizeMake(G_getW(descBg), 50), nextLvStr, fontSize, kCCTextAlignmentLeft)
    desLabel1:setColor(G_ColorWhite)
    descBg:addChild(desTv1)
    desTv1:setPosition(ccp(0, 0))
    desTv1:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv1:setMaxDisToBottomOrTop(5)

    local progressPosY = 100

    if lvinfo then
        local cellData={}
        local studyTb=planeZjgxVoApi:getStudyList()

        --@研究队列
        if studyTb then
            for k, v in pairs(studyTb) do
                if v.sid ~= self.sid then
                    table.insert(cellData,{1,v})
                else
                    local leftTime = v.q - base.serverTime
                    local timeStr=GetTimeStr(leftTime)
                    local skillInfo = planeZjgxVoApi:getNewSkillInfoById(self.sid)
                    local curlv = skillInfo.lv
                    local totalTime = planeZjgxVoApi:studyNewSkillNeedTime(self.sid, curlv+1)
                    if timeStr then
                        -- 进度条
                        local progressPosX = self.bgSize.width*0.5

                        AddProgramTimer(self.dialogBg,ccp(progressPosX, 100),11,22,"","newUI_proBkg.png","newUI_pro.png",33)
                        local progress = tolua.cast(self.dialogBg:getChildByTag(11),"CCProgressTimer")
                        progress:setPercentage((1-leftTime/totalTime)*100)

                        -- 时间字符串
                        local lbY = progressPosY + 30
                        local timeSp = G_addSp(self.dialogBg, ccp(progressPosX-20, lbY), "newUI_timeIcon.png", {anchorCcp=ccp(1,0.5), childNum=2})	
                        local timeLb=G_addLb(self.dialogBg, ccp(progressPosX-20, lbY), timeStr, 22, {anchorCcp=ccp(0,0.5)})

                        if self.studyList==nil then
                            self.studyList={}
                        end
                        table.insert(self.studyList,{label=timeLb,sid=v.sid,time=v.q,progress=progress,totalTime=totalTime})
                    end
                end
            end
            --有研究队列
            -- if SizeOfTable(studyTb)<planeZjgxVoApi:getMaxStudyListNum() then
            --     --研究队列未满
            -- else
            --     --研究队列已满
            -- end
        else
            --研究队列为空
            table.insert(cellData,{1,nil})
        end

        --前置页签累计点满点数
        local id = tonumber(RemoveFirstChar(self.sid))
        if lvinfo.preSum and id>20 then
            table.insert(cellData,{2,{preSum=lvinfo.preSum}})
        end

        --@前置技能
        if lvinfo.preSkill then
            for k, v in pairs(lvinfo.preSkill) do
                if (not G_isGermony()) or (v[1] ~= "s20") then --德国"激昂"技能去掉"戏谑"前置技能的限制（德国不开放戏谑技能）
                    table.insert(cellData,{3,{sid=v[1],lv=v[2]}})
                end
            end
        end

        --@新道具
        if lvinfo.p then
            for k, v in pairs(lvinfo.p) do
                local name,pic,desc,id,index,eType,equipId,bgname=getItem(k,"p",v)
                local ownNum=bagVoApi:getItemNumId(id)
                local item={name=name,needNum=v,num=ownNum,pic=pic,desc=desc,id=id,type="p",index=index,key=k,eType=eType,equipId=equipId,bgname=bgname,callback=function(isReturn)
                    if isReturn then
                        bagVoApi:addBag(id,math.ceil(v*self.skillCfg.returnRes))
                    else
                        local realUseNum = math.min(v, ownNum)
                        bagVoApi:useItemNumId(id,realUseNum)
                    end
                end}
                table.insert(cellData,{4,item})
            end
        end

        --@资源
        if lvinfo.r then
            local rrate = planeZjgxVoApi:getSkillStudyResCostBuff()
            for i=1,4 do
                local k="r"..i
                if lvinfo.r[k] then
                    local r = {}
                    local rcost = math.floor(lvinfo.r[k]*(1-rrate))
                    r[k] = rcost

                    local picName=G_getResourceIcon1(k)
                    local ownNum=playerVoApi:getResByType(k)
                    local item={pic=picName,needNum=rcost,num=ownNum,index=i,callback=function(isReturn)
                        if isReturn then -- 取消研究的回调
                            
                        else
                            playerVoApi:costResource(r)
                        end
                    end}
                    table.insert(cellData,{5,item})
                end
            end
        end

        --当前的技能是否正在研究中
        local isStudying=planeZjgxVoApi:isNewSkillStudying(self.sid)
        local tvBgY = 120
        --是否可以研究
        local isCanStudy=true
        if isStudying then
            tvBgY = progressPosY + 50
        end
        local tvBgHeight = descBg:getPositionY()-descBg:getContentSize().height-10-tvBgY

        local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
        tvBg:setContentSize(CCSizeMake(self.bgSize.width-10, tvBgHeight))
        tvBg:setAnchorPoint(ccp(0.5,0))
        tvBg:setPosition(self.bgSize.width/2,tvBgY)
        tvBg:setOpacity(0)
        self.dialogBg:addChild(tvBg)

        -- 条件的title
        local tvTitleBg=CCSprite:createWithSpriteFrameName("plane_zjgx_line2.png")
        tvTitleBg:setAnchorPoint(ccp(0.5,1))
        tvTitleBg:setPosition(tvBg:getContentSize().width/2,tvBg:getContentSize().height)
        tvBg:addChild(tvTitleBg)
        local tvTitle=GetTTFLabel(getlocal("plane_skill_condition_text"),20,true)
        tvTitle:setPosition(getCenterPoint(tvTitleBg))
        tvTitleBg:addChild(tvTitle)

        local tvSize=CCSizeMake(tvBg:getContentSize().width,tvTitleBg:getPositionY()-tvTitleBg:getContentSize().height-5)
        local cellW,cellH=tvSize.width, 50
        local function tvCallBack(handler,fn,index,cel)
            if fn=="numberOfCellsInTableView" then
                return SizeOfTable(cellData)
            elseif fn=="tableCellSizeForIndex" then
                return  CCSizeMake(cellW,cellH)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                -- 背景
                local bgSp = G_addScale9Sp(cell, ccp(cellW/2, 0), "grayAlphaCommonBG.png", CCRect(10,10,1,1), CCSizeMake(cellW, cellH), {anchorCcp=ccp(0.5, 0), childNum=1})
                if index%2 == 0 then
                    bgSp:setOpacity(0)
                end

                local fontSize=G_getLS(22, 15)
                local data=cellData[index+1]
                local showType=data[1]
                local showData=data[2]
                local stateSp=nil
                local btnImage=nil
                local leftInterval = G_getLS(70, 30)  -- 距离底板左侧边缘的间隔
                local numBeginX = 170
                local resIconSize = 40
                if showType==1 then --@研究队列
                    local lbStr2
                    local timeStr
                    local lb
                    if showData then
                        stateSp=CCSprite:createWithSpriteFrameName("newUI_deldel.png")
                        btnImage={"newUI_arrow.png","newUI_arrow.png","newUI_arrow.png"}
                        timeStr=GetTimeStr(showData.q - base.serverTime)
                    else
                        lbStr2=GetTimeStr(planeZjgxVoApi:studyNewSkillNeedTime( self.sid,curLevel+1 ))
                        stateSp=CCSprite:createWithSpriteFrameName("newUI_gou.png")
                    end

                    if showData then -- 有正在研究的队列
                        local skillBg, skillIcon = self:getSkillIcon(bgSp, ccp(leftInterval+resIconSize/2, cellH/2), ccp(0.5, 0.5), showData.sid, function()end)
                        local bgScale = resIconSize/G_getW(skillIcon)
                        skillIcon:setScale(bgScale)
                        skillBg:setOpacity(0)
                    else -- 研究队列为空
                        -- local clockSp = G_addSp(bgSp, ccp(leftInterval, cellH/2), "newUI_timeIcon.png", {anchorCcp=ccp(0, 0.5), childNum=1})
                        -- clockSp:setScale(resIconSize/G_getW(clockSp))
                        G_addWrapLb(bgSp, ccp(leftInterval, cellH/2), getlocal("plane_skill_can_study"), fontSize, 180, {anchorCcp=ccp(0,0.5), lbType="left", fColor=G_ColorEquipGreen})
                    end
                    if lbStr2 then
                        G_addLb(bgSp, ccp(numBeginX, cellH/2), lbStr2, fontSize, {anchorCcp=ccp(0,0.5), fColor=G_ColorEquipGreen})
                    end

                    if timeStr then
                        local timeLb=G_addLb(bgSp, ccp(numBeginX, cellH/2), timeStr, fontSize, {anchorCcp=ccp(0,0.5), fColor=G_ColorRed})
                        if self.studyList==nil then
                            self.studyList={}
                        end
                        table.insert(self.studyList,{label=timeLb,sid=showData.sid,time=showData.q})
                    end
                    -- if isStudying and lb then
                    --     lb:setColor(G_ColorWhite)
                    --     stateSp=nil
                    -- end
                elseif showType==2 then --前置页点满点数
                    -- 数字背景
                    local tipIcon = G_addSp(bgSp, ccp(15,cellH/2), "NumBg.png", {anchorCcp=ccp(0,0.5)})

                    local sunNum = planeZjgxVoApi:getNewSkillSunNum()
                    local sunNumLb = G_addLb(tipIcon, getCenterPoint(tipIcon), FormatNumber(sunNum), 16, {anchorCcp=ccp(0.5,0.5)})

                    local str=getlocal("plane_skilltree_tab2_tip2",{showData.preSum})
                    local lb = G_addWrapLb(bgSp, ccp(tipIcon:getPositionX()+tipIcon:getContentSize().width+5,cellH/2), str, fontSize, 320, {anchorCcp=ccp(0,0.5), lbType="left", fColor=lbColor})

                    local _curLv=planeZjgxVoApi:getNewSkillSunNum() or 0
                    if _curLv>=showData.preSum then
                        lb:setColor(G_ColorEquipGreen)
                        stateSp=CCSprite:createWithSpriteFrameName("newUI_gou.png")
                    else
                        lb:setColor(G_ColorRed)
                        stateSp=CCSprite:createWithSpriteFrameName("newUI_deldel.png")
                        btnImage={"newUI_goto.png","newUI_goto.png","newUI_goto.png"}
                    end
                    -- if isStudying then
                    --     lb:setColor(G_ColorWhite)
                    --     stateSp=nil
                    --     btnImage=nil
                    -- end
                elseif showType==3 then --@前置技能
                    local _curLv=planeZjgxVoApi:getNewSkillInfoById(showData.sid).lv or 0

                    -- 科技图标
                    local skillBg, skillIcon = self:getSkillIcon(bgSp, ccp(leftInterval + resIconSize/2, cellH/2), ccp(0.5, 0.5), showData.sid, function()end)
                    local bgScale = resIconSize/G_getW(skillIcon)
                    skillBg:setScale(bgScale)

                    -- 科技需要的等级
                    local lb = G_addLb(bgSp, ccp(numBeginX, cellH/2), G_LV()..showData.lv, fontSize, {anchorCcp=ccp(0,0.5)})
                    if _curLv>=showData.lv then
                        lb:setColor(G_ColorEquipGreen)
                        stateSp=CCSprite:createWithSpriteFrameName("newUI_gou.png")
                    else
                        lb:setColor(G_ColorRed)
                        stateSp=CCSprite:createWithSpriteFrameName("newUI_deldel.png")
                        btnImage={"newUI_goto.png","newUI_goto.png","newUI_goto.png"}
                    end
                    -- if isStudying then
                    --     lb:setColor(G_ColorWhite)
                    --     stateSp=nil
                    --     btnImage=nil
                    -- end
                elseif showType==4 then --@新道具
                    -- 图标
                    local icon,scale=G_getItemIcon(showData,100)
                    scale=resIconSize/icon:getContentSize().width
                    icon:setScale(scale)
                    icon:setPosition(leftInterval+icon:getContentSize().width*scale/2,cellH/2)
                    bgSp:addChild(icon)

                    -- 道具名字
                    -- local itemNameLb = G_addLb(bgSp, ccp(60, cellH/2), showData.name, fontSize, {anchorCcp=ccp(0,0.5)})

                    -- 拥有及消耗数量
                    local ownNum=showData.num
                    local needNum=showData.needNum
                    local str = ownNum.."/"..needNum
                    local lb = G_addLb(bgSp, ccp(numBeginX, cellH/2), str, fontSize, {anchorCcp=ccp(0,0.5)})
                    if ownNum>=needNum then
                        lb:setColor(G_ColorEquipGreen)
                        -- itemNameLb:setColor(G_ColorEquipGreen)
                        stateSp=CCSprite:createWithSpriteFrameName("newUI_gou.png")
                    else
                        lb:setColor(G_ColorRed)
                        -- itemNameLb:setColor(G_ColorRed)
                        stateSp=CCSprite:createWithSpriteFrameName("newUI_deldel.png")
                        btnImage={"newUI_plusBtn.png","newUI_plusBtn.png","newUI_plusBtn.png"}
                    end
                    -- if isStudying then
                    --     lb:setColor(G_ColorWhite)
                    --     stateSp=nil
                    --     btnImage=nil
                    -- end
                elseif showType==5 then --@资源
                    -- 图标
                    local icon=CCSprite:createWithSpriteFrameName(showData.pic)
                    local iconScale = resIconSize/G_getW(icon)
                    icon:setPosition(leftInterval+icon:getContentSize().width*iconScale/2,cellH/2)
                    icon:setScale(iconScale)
                    bgSp:addChild(icon)
                    -- 资源名字
                    -- local nameStr = G_getResourceNameByKey("r"..showData.index)
                    -- local resNameLb = G_addLb(bgSp, ccp(60, cellH/2), nameStr, fontSize, {anchorCcp=ccp(0,0.5)})

                    -- 拥有/消耗数量
                    local ownNum=showData.num
                    local needNum=showData.needNum
                    local str = FormatNumber(ownNum).."/"..FormatNumber(needNum)
                    local lb = G_addLb(bgSp, ccp(numBeginX,cellH/2), str, fontSize, {anchorCcp=ccp(0,0.5)})
                    if ownNum>=needNum then
                        lb:setColor(G_ColorEquipGreen)
                        -- resNameLb:setColor(G_ColorEquipGreen)
                        stateSp=CCSprite:createWithSpriteFrameName("newUI_gou.png")
                    else
                        lb:setColor(G_ColorRed)
                        -- resNameLb:setColor(G_ColorRed)
                        stateSp=CCSprite:createWithSpriteFrameName("newUI_deldel.png")
                        btnImage={"newUI_plusBtn.png","newUI_plusBtn.png","newUI_plusBtn.png"}
                    end
                    -- if isStudying then
                    --     lb:setColor(G_ColorWhite)
                    --     stateSp=nil
                    --     btnImage=nil
                    -- end
                end

                if stateSp then
                    stateSp:setPosition(cellW-100,cellH/2)
                    bgSp:addChild(stateSp)
                end

                if btnImage then
                    isCanStudy=false
                    local button
                    local function onBtnHandler(tag,obj)
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local function onBtnTouchHandler()
                            if tag==1 then
                                self:speedUp(showData, curLevel)
                            elseif tag == 2 then
                                if self.parent and self.parent.tabClick then
                                    closeDialog()
                                    self.parent:tabClick(1)
                                end
                            elseif tag==3 then
                                if self.parent and self.parent.jumpToSkill then
                                    closeDialog()
                                    self.parent:jumpToSkill(showData.sid)
                                end
                            elseif tag==4 then
                                local function buyCallBack()
                                    self:initStudyUI()
                                    eventDispatcher:dispatchEvent("plane.newskill.refresh",{})
                                end

                                local function closeFunc()
                                    base:removeFromNeedRefresh(self)
                                    self:close()
                                end

                                planeZjgxVoApi:buyUpgradeProp(buyCallBack,self.layerNum+1, showData.key, closeFunc)
                            elseif tag==5 then                              
                                local rType = showData.index
                                local rcost = showData.needNum
                                local function callBack()
                                    self:initStudyUI()
                                    eventDispatcher:dispatchEvent("plane.newskill.refresh",{})
                                end

                                G_showBuyResDialog(self.layerNum+1, rType, rcost, callBack)
                            end
                        end
                        G_touchedItem(button,onBtnTouchHandler,0.8)
                    end
                    button=GetButtonItem(btnImage[1],btnImage[2],btnImage[3],onBtnHandler,showType)
                    button:setScale((cellH-10)/button:getContentSize().height)
                    button:setAnchorPoint(ccp(0.5,0.5))
                    local menu=CCMenu:createWithItem(button)
                    menu:setTouchPriority(-(self.layerNum-1)*20-4)
                    menu:setPosition(ccp(cellW-button:getContentSize().width/2-25,cellH/2))
                    cell:addChild(menu, 2)
                end

                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded" then
            end
        end
        local hd=LuaEventHandler:createHandler(tvCallBack)
        local tv=LuaCCTableView:createWithEventHandler(hd,tvSize,nil)
        tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        tv:setMaxDisToBottomOrTop(100)
        tv:setPosition(0,3)
        tvBg:addChild(tv)

        local btnTag=11
        local btnStr=getlocal("startResearch")
        if isStudying==true then
            isCanStudy=true
            btnTag=12
            btnStr=getlocal("cancel")
        end

        -- local button

        -- local btnScale=1
        -- button=GetButtonItem("newUI_btn1.png","newUI_btn1.png","newUI_btn1.png",buttonHandler,btnTag,btnStr,24/btnScale)
        -- button:setScale(btnScale)
        -- button:setAnchorPoint(ccp(0.5,0.5))
        -- local menu=CCMenu:createWithItem(button)
        -- menu:setTouchPriority(-(self.layerNum-1)*20-4)
        -- menu:setPosition(ccp(self.bgSize.width/2,20+button:getContentSize().height*button:getScale()/2))
        -- self.dialogBg:addChild(menu)
        -- button:setEnabled(isCanStudy)

        self:initBtn(isCanStudy, cellData)
    end
end

-- 刷新研究对列的数据
function planeSkillStudyDialog:refreshStudyList()
    if self.studyList ~= nil then
        local studyTb=planeZjgxVoApi:getStudyList()
        for kk, vv in pairs(self.studyList) do
            for k, v in pairs(studyTb) do
                if v.sid == self.sid then
                    vv.time = v.q
                    do break end
                end
            end
        end
    end
end

function planeSkillStudyDialog:initBtn(isCanStudy, cellData)
    local skillInfo,maxLv=planeZjgxVoApi:getNewSkillInfoById(self.sid)
    local curLevel=skillInfo.lv or 0
    local studyTb=planeZjgxVoApi:getStudyList()
    local btnY = 50

    --立即研究需要花费的钻石数
    local gemCount = planeZjgxVoApi:getQuickGemCost(self.sid, curLevel+1)

    local function buttonHandler(tag,obj)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        if tag==11 then -- 研究
            local function studyCallBack()
                --TODO 更新道具和资源
                for k, v in pairs(cellData) do
                    if v and v[2] and v[2].callback then
                        v[2].callback()
                    end
                end
                self:initStudyUI()
            end
            planeZjgxVoApi:upgradeNewSkill(self.sid,studyCallBack)
        elseif tag==12 then -- 取消研究
            local function cancelRequestCallBack()
                --取消后要加减去的资源和道具返回一半
                for k, v in pairs(cellData) do
                    if v and v[2] and v[2].callback then
                        v[2].callback(true)
                    end
                end
                self:initStudyUI()
            end

            local function cancelFunc()
                planeZjgxVoApi:cancelUpgradeNewSkill(self.sid,cancelRequestCallBack,self.layerNum + 1)
            end
            smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), cancelFunc, getlocal("dialog_title_prompt"), getlocal("cancel_study"), nil, self.layerNum)
        elseif tag==13 then -- 加速
            local showData
            for k, v in pairs(studyTb) do
                if v.sid == self.sid then
                    showData = v
                end
            end
            if showData then
                self:speedUp(showData, curLevel)
            end
        elseif tag==14 then -- 立即研究
            local function callFun()
                local function studyImmeCallBack()
                    -- 更新道具数量
                    for k, v in pairs(cellData) do
                        local showType=v[1]
                        if v and v[1] and v[1] == 4 and v[2] and v[2].callback then
                            v[2].callback()
                        end
                    end

                    self:initStudyUI()
                end

                planeZjgxVoApi:speedupUpgradeNewSkillImme(self.sid, studyImmeCallBack)
            end

            local function closeFunc()
                self:close()
            end

            if gemCount==0 then
                callFun()
            else
                G_checkGem(gemCount,getlocal("newUI_speed_lb31", {gemCount}),self.layerNum+1,callFun,closeFunc)
            end
        end
    end

    local costY = 100
    -- 普通研究按钮
    local timeConsume = planeZjgxVoApi:studyNewSkillNeedTime(self.sid, curLevel+1)
    local studyItem, studyMenu = G_addBtn(self.dialogBg, self.layerNum, ccp(self.bgSize.width/2, btnY), getlocal("startResearch"), "newUI_btn1.png", "newUI_btn1.png", buttonHandler, {anchorCcp=ccp(0.5, 0.5), tag=11})

    -- 时建消耗展示
    local timeCostNode=CCNode:create()
    timeCostNode:setAnchorPoint(ccp(0.5,0.5))
    self.dialogBg:addChild(timeCostNode)

    local clockSp = G_addSp(timeCostNode, ccp(0, 0), "newUI_timeIcon.png", {anchorCcp=ccp(0, 0.5), childNum=1})
    local timeLb = G_addLb(timeCostNode, ccp(clockSp:getPositionX()+G_getW(clockSp) + 5, 0), GetTimeStr(timeConsume), 20, {anchorCcp=ccp(0,0.5), childNum=2})
    
    timeCostNode:setContentSize(CCSizeMake(G_getW(clockSp) + G_getW(timeLb) + 5,1))
    timeCostNode:setPosition(ccp(studyMenu:getPositionX(), costY))

    if studyTb then -- 有正在研究的科技
        local isStudying=planeZjgxVoApi:isNewSkillStudying(self.sid)
        if isStudying == true then -- 当前科技正在研究
            -- 取消
            local cancelItem = G_addBtn(self.dialogBg, self.layerNum, ccp(self.bgSize.width/2 - 150, btnY), getlocal("cancel"), "newUI_btn2.png", "newUI_btn2.png", buttonHandler, {anchorCcp=ccp(0.5, 0.5), tag=12})

            -- 加速
            local speedUpItem = G_addBtn(self.dialogBg, self.layerNum, ccp(self.bgSize.width/2 + 150, btnY), getlocal("accelerateBuild"), "newUI_btn1.png", "newUI_btn1.png", buttonHandler, {anchorCcp=ccp(0.5, 0.5), tag=13})

            studyMenu:setPositionX(9999)
        else -- 有其他正在研究的科技
            -- 研究（置灰）
            studyMenu:setPositionX(self.bgSize.width/2)
            studyItem:setEnabled(false)
        end

    else --研究队列为空

        studyMenu:setPositionX(self.bgSize.width/2 + 150)

        -- 立即研究按钮
        local fastStudyItem, fastStudyMenu = G_addBtn(self.dialogBg, self.layerNum, ccp(self.bgSize.width/2 - 150, btnY), getlocal("newUI_speed_lb14"), "newUI_btn2.png", "newUI_btn2.png", buttonHandler, {anchorCcp=ccp(0.5, 0.5), tag=14})

        -- 立即研究钻石消耗数量展示
        local gemCostNode = CCNode:create()
        gemCostNode:setAnchorPoint(ccp(0.5,0.5))
        self.dialogBg:addChild(gemCostNode)
        local goldIconSp = G_addSp(gemCostNode, ccp(0, 0), "IconGold.png", {anchorCcp=ccp(0,0.5), childNum=1})
        local costLb=G_addLb(gemCostNode, ccp(goldIconSp:getPositionX() + G_getW(goldIconSp), 0), gemCount, 20, {anchorCcp=ccp(0,0.5), childNum=2})
        gemCostNode:setContentSize(CCSizeMake(G_getW(goldIconSp) + G_getW(costLb),1))
        gemCostNode:setPosition(ccp(fastStudyMenu:getPositionX(), costY))

        if playerVoApi:getGems() >= gemCount then
            costLb:setColor(G_ColorWhite)
        else
            costLb:setColor(G_ColorRed)
        end

        if isCanStudy then -- 满足研究条件
            studyItem:setEnabled(true)
        else
            -- 立即研究
            local preSkillEnough = true -- 前置科技条件判断
            local lvinfo=planeZjgxVoApi:getNewSkillCfgByLv(self.sid,curLevel+1)
            if lvinfo.preSkill then
                for k, v in pairs(lvinfo.preSkill) do
                    local sid = v[1]
                    local needLv = v[2]
                    local _curLv=planeZjgxVoApi:getNewSkillInfoById(sid).lv or 0
                    if _curLv<needLv then
                        preSkillEnough = false
                        do break end
                    end
                end
            end
            fastStudyItem:setEnabled(preSkillEnough)

            -- 研究
            studyItem:setEnabled(false)
        end
    end

    timeCostNode:setPositionX(studyMenu:getPositionX())

end

-- 使用道具加速研究的逻辑
function planeSkillStudyDialog:speedUp(showData, curLevel)
    if self.consumeGems==nil then
        do return end
    end
    if self.consumeGems and self.consumeGems[showData.sid] then
        local _price=self.consumeGems[showData.sid]

        local function speedUpCallBck()
            local price=self.consumeGems[showData.sid]
            playerVoApi:setGems(playerVoApi:getGems()-price)
            self:initStudyUI()
        end
        
        local function onSureLogic()
            planeZjgxVoApi:speedupUpgradeNewSkill(showData.sid,speedUpCallBck)
        end

        local function superUpgradeHandler()
            self:refreshStudyList()
            self:tick()
            local _priceNew=self.consumeGems[showData.sid]
            if _priceNew>playerVoApi:getGems() then --金币不足
                GemsNotEnoughDialog(nil,nil,_priceNew-playerVoApi:getGems(),self.layerNum+2,_priceNew)
            else
                if _priceNew > 0 then
                    local contenStr=getlocal("speedUp",{_priceNew})
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onSureLogic,getlocal("dialog_title_prompt"),contenStr,nil,self.layerNum+2)
                else
                    onSureLogic()
                end
            end
        end

        --使用加速道具
        if base.speedUpPropSwitch == 1 and newGuidMgr:isNewGuiding() == false then
            if self.speedUpSmallDialog ~= nil then
                self.speedUpSmallDialog:close()
                self.speedUpSmallDialog = nil
            end
            require "luascript/script/componet/speedUpPropSmallDialog"
            local needTb = {showData,curLevel+1}
            self.speedUpSmallDialog = speedUpPropSmallDialog:new(8, needTb, superUpgradeHandler)
            self.speedUpSmallDialog:init(self.layerNum + 1)
        else
            local tipStr = getlocal("championshipWar_second_tip_des", {_price})
            G_checkGem(_price,tipStr,self.layerNum+1,onSureLogic)
        end
    end
end

function planeSkillStudyDialog:initStudyDialog(sid)
    self.sid=sid
	self.skillCfg=planeZjgxVoApi:getNewSkillCfg()

    self:initStudyUI()
    base:addNeedRefresh(self)


    local function changeRefresh( )
        self:initStudyUI()
    end
    self.refreshListener = changeRefresh
    eventDispatcher:addEventListener("plane.newskill.upgradeRefresh",self.refreshListener)
end

function planeSkillStudyDialog:dispose()
    if self.refreshListener then
        eventDispatcher:removeEventListener("plane.newskill.upgradeRefresh",self.refreshListener)
    end
    self.canSpeedTime = nil
    self.layerNum = nil
    self.dialogBg = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    
    self = nil
end

function planeSkillStudyDialog:tick()
    if self then
        if self.studyList then
            for k, v in pairs(self.studyList) do
                if v and v.label and tolua.cast(v.label,"CCLabelTTF") and v.time then
                    if self.consumeGems==nil then
                        self.consumeGems={}
                    end
                    local leftTime = (v.time-base.serverTime)
                    if leftTime > self.canSpeedTime then
                        self.consumeGems[v.sid]=math.ceil((leftTime - (self.canSpeedTime or 0))/self.skillCfg.gold2Time)
                    else
                        self.consumeGems[v.sid]=0
                    end

                    if leftTime<0 then
                        self:initStudyUI()
                    else
                        tolua.cast(v.label,"CCLabelTTF"):setString(GetTimeStr(v.time - base.serverTime))
                        if v.progress and tolua.cast(v.progress, "CCProgressTimer") then -- 进度条
                            v.progress:setPercentage((1-leftTime/v.totalTime)*100)
                        end

                    end
                end
            end
        end
    end
end