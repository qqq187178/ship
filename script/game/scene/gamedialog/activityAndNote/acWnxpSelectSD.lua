-- 活动(wnxp) 选择小面板
acWnxpSelectSD=smallDialog:new()
function acWnxpSelectSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 540
    nc.dialogHeight = 615
    nc.showType = nil--"boatSkin"涂装  "xp"芯片
    nc.plistTb = nil--涂装加载的图片
    return nc
end

function acWnxpSelectSD:init(layerNum,selectTb,callBack,descStr,titleStr,btnStr,showType)
    self.layerNum = layerNum
    self.showType = showType
    if self.showType == "boatSkin" then
        self.dialogHeight = 625
    elseif self.showType == "badge" then
        self.dialogHeight = 750
    else
        self.dialogHeight = 500
    end
    local fontSize = G_getLS(20,18)

    local descLb
    if descStr then
        descLb=GetTTFLabelWrap(descStr,fontSize,CCSizeMake(self.dialogWidth - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        self.dialogHeight = self.dialogHeight + descLb:getContentSize().height + 20
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))

    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)

    local titleLb=GetTTFLabelWrap(titleStr,fontSize,CCSizeMake(self.dialogWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)
    titleLb:setColor(G_subTitleColor)

    if descLb then
        descLb:setAnchorPoint(ccp(0,1))
        descLb:setPosition(10,self.dialogHeight-60)
        self.bgLayer:addChild(descLb)
        descLb:setColor(G_ColorBlue)
    end
    
    self.blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    if descLb then
        self.blackBg:setContentSize(CCSize(self.dialogWidth-4,descLb:getPositionY() - descLb:getContentSize().height - 80))
    else
        self.blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-120))
    end
    self.blackBg:setAnchorPoint(ccp(0.5,0))
    self.blackBg:setPosition(ccp(self.dialogWidth/2,70))
    self.bgLayer:addChild(self.blackBg)
    
    local selectIndex = 1
    local selectedIndex = acWnxpVoApi:getSelectedIndex()
    if selectedIndex and selectedIndex == 1 then
        selectIndex = 2
    end
    local vo = acWnxpVoApi:getAcVo()
    if self.showType == "badge" then
        selectIndex=acWnxpVoApi:getSelectedIndexV3()
    end

    if self.showType == "badge" and vo.appear and (vo.appear == 4 or vo.appear == 6) then
        selectIndex=acWnxpVoApi:getSelectedIndexV4(SizeOfTable(selectTb))
    end

    if self.showType == "xp" then
        local lbDescription=GetTTFLabelWrap(getlocal("tactical_chip_attTip"),fontSize,CCSize(self.dialogWidth - 20, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        lbDescription:setAnchorPoint(ccp(0.5,0))
        lbDescription:setPosition(self.dialogWidth*0.5,60)
        self.bgLayer:addChild(lbDescription)
        
        self.blackBg:setPositionY(self.blackBg:getPositionY() + lbDescription:getContentSize().height+5)
        self.blackBg:setContentSize(CCSizeMake(self.blackBg:getContentSize().width,self.blackBg:getContentSize().height - lbDescription:getContentSize().height-5))

        local chipId = "z"..RemoveFirstChar(selectTb[selectIndex].key)
        local chipCfg = tacticalVoApi:getChipCfgById(chipId)
        local typeTbAfterSort
        if chipCfg and chipCfg.attAll then
            typeTbAfterSort = tacticalVoApi:getTypeTbBysortAddValueTb(chipCfg.attAll)
        end   
        local bg = CCSprite:createWithSpriteFrameName("acwnxp_bgSmall.jpg")
        bg:setAnchorPoint(ccp(0.5,0))
        bg:setPosition(self.blackBg:getContentSize().width*0.5,self.blackBg:getContentSize().height-bg:getContentSize().height)
        self.blackBg:addChild(bg)

        local strongLb = GetTTFLabel(getlocal("superEquip_infoStrong",{tacticalVoApi:getChipStrongByChipId(chipId)}),fontSize)
        strongLb:setAnchorPoint(ccp(1,0.5))
        strongLb:setPosition(ccp(bg:getPositionX() + bg:getContentSize().width*0.5-10, bg:getPositionY() - 15))
        self.blackBg:addChild(strongLb)

        local attLb = GetTTFLabelWrap(tacticalVoApi:getChipNameById(chipId)..":",fontSize,CCSizeMake(bg:getContentSize().width-100-strongLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        attLb:setAnchorPoint(ccp(0,0.5))
        attLb:setPosition(bg:getPositionX() - bg:getContentSize().width*0.5+10,bg:getPositionY() - 15)
        self.blackBg:addChild(attLb)
        attLb:setColor(G_ColorBlue)

        local tvH = bg:getPositionY() - 30
        local function tvCallBack(handler, fn, idx, cel)
            if fn == "numberOfCellsInTableView" then
                if typeTbAfterSort then
                    return math.ceil(SizeOfTable(typeTbAfterSort)/2)
                end
                return 0
            elseif fn == "tableCellSizeForIndex" then
                return CCSizeMake(self.blackBg:getContentSize().width, tvH/math.ceil(SizeOfTable(typeTbAfterSort)/2))
            elseif fn == "tableCellAtIndex" then
                local cell = CCTableViewCell:new()
                cell:autorelease()
                local attPosY = tvH/math.ceil(SizeOfTable(typeTbAfterSort)/2) * 0.5
                for i=1,2 do
                    local index = idx * 2 + i
                    if i <= SizeOfTable(typeTbAfterSort) then
                        local valueType = typeTbAfterSort[index]
                        local name,pic,picBg = tacticalVoApi:getAddValueInfo(valueType)
                        local curValueStr
                        if valueType=="first" or valueType=="troopsAdd" or valueType=="arp" or valueType=="armor" then --先手值和带兵量不是百分比
                            curValueStr=(chipCfg.attAll[valueType] or 0)
                        else
                            curValueStr=((chipCfg.attAll[valueType] or 0)*100).."%"
                        end

                        local attNameLb = GetTTFLabel(getlocal(name),fontSize)
                        attNameLb:setAnchorPoint(ccp(0,0.5))
                        cell:addChild(attNameLb)

                        local attValueLb = GetTTFLabel("+"..curValueStr,fontSize)
                        attValueLb:setAnchorPoint(ccp(0,0.5))
                        attValueLb:setColor(G_ColorEquipGreen)
                        cell:addChild(attValueLb)

                        if i == 2 then
                            attNameLb:setPosition(self.blackBg:getContentSize().width*0.5+20,attPosY)
                        else
                            attNameLb:setPosition(20,attPosY)
                        end
                        attValueLb:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width,attNameLb:getPositionY())
                    end
                end
                return cell
            elseif fn == "ccTouchBegan" then
                return true
            elseif fn == "ccTouchMoved" then
            elseif fn == "ccTouchEnded" then
            end
        end
        local hd = LuaEventHandler:createHandler(tvCallBack)
        local tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.blackBg:getContentSize().width, tvH), nil)
        tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
        tv:setMaxDisToBottomOrTop(80)
        tv:setPosition(0, 0)
        self.blackBg:addChild(tv)

        local function selectFun(tag)
            if selectIndex ~= tag then
                selectIndex = tag
                for k,v in pairs(selectTb) do
                    local selectSp = tolua.cast(bg:getChildByTag(10+k),"CCSprite")
                    if k == tag then
                        selectSp:setVisible(true)
                    else
                        selectSp:setVisible(false)
                    end
                end
                chipId = "z"..RemoveFirstChar(selectTb[selectIndex].key)
                chipCfg = tacticalVoApi:getChipCfgById(chipId)
                if chipCfg then
                    if chipCfg.attAll then
                        typeTbAfterSort = tacticalVoApi:getTypeTbBysortAddValueTb(chipCfg.attAll)
                    end
                    tv:reloadData()
                    local nameStr = tacticalVoApi:getChipNameById(chipId)
                    attLb:setString(nameStr..":")
                    strongLb:setString(getlocal("superEquip_infoStrong",{tacticalVoApi:getChipStrongByChipId(chipId)}))
                end
            end
        end
        local poxTb = {{127,97},{393,97}}
        for k,v in pairs(selectTb) do
            local fIcon = tacticalVoApi:getChipFragmentIconById(v.key,selectFun)
            fIcon:setAnchorPoint(ccp(0.5,0.5))
            fIcon:setPosition(ccp(poxTb[k][1],poxTb[k][2]))
            fIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
            bg:addChild(fIcon)
            fIcon:setTag(k)

            local selectSp = CCSprite:createWithSpriteFrameName("acwnxp_select_circle.png")
            selectSp:setAnchorPoint(ccp(0.5,0.5))
            selectSp:setPosition(ccp(poxTb[k][1],poxTb[k][2]))
            bg:addChild(selectSp)
            selectSp:setTag(10+k)

            local nameLb = GetTTFLabelWrap(tacticalVoApi:getChipFragmentNameById(v.key),fontSize,CCSizeMake(263,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
            nameLb:setAnchorPoint(ccp(0.5,0))
            nameLb:setPosition(poxTb[k][1],200)
            bg:addChild(nameLb)

            local numLb = GetTTFLabel("x"..tostring(v.num),fontSize)
            numLb:setAnchorPoint(ccp(0.5,0.5))
            numLb:setPosition(poxTb[k][1],34)
            bg:addChild(numLb)
            
            if selectIndex ~= k then
                selectSp:setVisible(false)
            end
        end
    elseif self.showType == "overload" then
        local lbDescription=GetTTFLabelWrap(getlocal("tactical_chip_attTip"),fontSize,CCSize(self.dialogWidth - 20, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        lbDescription:setAnchorPoint(ccp(0.5,0))
        lbDescription:setPosition(self.dialogWidth*0.5,60)
        self.bgLayer:addChild(lbDescription)
        
        self.blackBg:setPositionY(self.blackBg:getPositionY() + lbDescription:getContentSize().height+5)
        self.blackBg:setContentSize(CCSizeMake(self.blackBg:getContentSize().width,self.blackBg:getContentSize().height - lbDescription:getContentSize().height-5))

        local partId = "c"..RemoveFirstChar(selectTb[selectIndex].key)
        local componentCfg = planeOverLoadVoApi:getPartCfgById(partId)

        require("luascript/script/game/gamemodel/plane/planePartVo")
        local partVo = planePartVo:new(partId)
        partVo:initWithData({0, 0})

        local curAtt = partVo:getAddAttBase() --当前属性
        local typeTbAfterSort = {}
        if curAtt and SizeOfTable(curAtt) > 0 then
            local buffKey,buffStrTb
            for k,v in pairs(curAtt) do
                buffKey = G_getBuffKeyById(k)
                if buffKey then
                    buffStrTb = planeOverLoadVoApi:getBuffDesc2(buffKey,v)                    
                    if buffStrTb and SizeOfTable(buffStrTb) > 1 then
                        table.insert(typeTbAfterSort, buffStrTb)
                    end
                end
            end
        end
        local bg
        if vo.appear < 8 then
            bg = CCSprite:createWithSpriteFrameName("acwnxp_bgSmall.jpg")
            bg:setAnchorPoint(ccp(0.5,0))
            bg:setPosition(self.blackBg:getContentSize().width*0.5,self.blackBg:getContentSize().height-bg:getContentSize().height)
            self.blackBg:addChild(bg)
        else
            bg = G_addSp_noPlist(self.blackBg,"public/acwnxp/acwnxp_bgSmall_v8.jpg",ccp(self.dialogWidth/2,50),{anchorCcp=ccp(0.5,0)})
        end
        

        local attLb = GetTTFLabelWrap(planeOverLoadVoApi:getPartNameById(partId)..":",fontSize,CCSizeMake(bg:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        attLb:setAnchorPoint(ccp(0,0.5))
        attLb:setPosition(bg:getPositionX() - bg:getContentSize().width*0.5,bg:getPositionY() - 15)
        self.blackBg:addChild(attLb)
        attLb:setColor(G_ColorBlue)

        local tvH = bg:getPositionY() - 30
        local function tvCallBack(handler, fn, idx, cel)
            if fn == "numberOfCellsInTableView" then
                if typeTbAfterSort then
                    return math.ceil(SizeOfTable(typeTbAfterSort)/2)
                end
                return 0
            elseif fn == "tableCellSizeForIndex" then
                return CCSizeMake(self.blackBg:getContentSize().width, tvH/math.ceil(SizeOfTable(typeTbAfterSort)/2))
            elseif fn == "tableCellAtIndex" then
                local cell = CCTableViewCell:new()
                cell:autorelease()
                local attPosY = tvH/math.ceil(SizeOfTable(typeTbAfterSort)/2) * 0.5
                for i=1,2 do
                    local index = idx * 2 + i
                    if typeTbAfterSort[index] then
                        local buffStrTb = typeTbAfterSort[index]

                        local valueType = buffStrTb[1]
                        local curValueStr = buffStrTb[2]

                        local attNameLb = GetTTFLabel(valueType,fontSize)
                        attNameLb:setAnchorPoint(ccp(0,0.5))
                        cell:addChild(attNameLb)

                        local attValueLb = GetTTFLabel("+"..curValueStr,fontSize)
                        attValueLb:setAnchorPoint(ccp(0,0.5))
                        attValueLb:setColor(G_ColorEquipGreen)
                        cell:addChild(attValueLb)

                        if i == 2 then
                            attNameLb:setPosition(self.blackBg:getContentSize().width*0.5+20,attPosY)
                        else
                            attNameLb:setPosition(20,attPosY)
                        end
                        attValueLb:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width,attNameLb:getPositionY())
                    end
                end
                return cell
            elseif fn == "ccTouchBegan" then
                return true
            elseif fn == "ccTouchMoved" then
            elseif fn == "ccTouchEnded" then
            end
        end
        local hd = LuaEventHandler:createHandler(tvCallBack)
        local tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.blackBg:getContentSize().width, tvH), nil)
        tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
        tv:setMaxDisToBottomOrTop(80)
        tv:setPosition(0, 0)
        self.blackBg:addChild(tv)

        local function selectFun(tag)
            if selectIndex ~= tag then
                selectIndex = tag
                for k,v in pairs(selectTb) do
                    local selectSp = tolua.cast(bg:getChildByTag(10+k),"CCSprite")
                    if k == tag then
                        selectSp:setVisible(true)
                    else
                        selectSp:setVisible(false)
                    end
                end
                partId = "c"..RemoveFirstChar(selectTb[selectIndex].key)
                local componentCfg = planeOverLoadVoApi:getPartCfgById(partId)
                if componentCfg then
                    local partVo = planePartVo:new(partId)
                    partVo:initWithData({0, 0})
            
                    local curAtt = partVo:getAddAttBase() --当前属性
                    typeTbAfterSort = {}
                    if curAtt and SizeOfTable(curAtt) > 0 then
                        local buffKey,buffStrTb
                        for k,v in pairs(curAtt) do
                            buffKey = G_getBuffKeyById(k)
                            if buffKey then
                                buffStrTb = planeOverLoadVoApi:getBuffDesc2(buffKey,v)                    
                                if buffStrTb and SizeOfTable(buffStrTb) > 1 then
                                    table.insert(typeTbAfterSort, buffStrTb)
                                end
                            end
                        end
                    end
                    tv:reloadData()
                    local nameStr = planeOverLoadVoApi:getPartNameById(partId)
                    attLb:setString(nameStr..":")
                end
            end
        end
        local poxTb = {{127,97},{393,97}}
        for k,v in pairs(selectTb) do
            local iSize=100
            local icon,iiScale=G_getItemIcon(v,100,false,self.layerNum,selectFun,nil,nil,nil,k)
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setPosition(ccp(poxTb[k][1],poxTb[k][2]))
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
            bg:addChild(icon)

            local selectSp = CCSprite:createWithSpriteFrameName("acwnxp_select_circle.png")
            selectSp:setAnchorPoint(ccp(0.5,0.5))
            selectSp:setPosition(ccp(poxTb[k][1],poxTb[k][2]))
            bg:addChild(selectSp)
            selectSp:setTag(10+k)

            local nameLb = GetTTFLabelWrap(planeOverLoadVoApi:getPartFragmentNameById(v.key),fontSize,CCSizeMake(263,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
            nameLb:setAnchorPoint(ccp(0.5,0))
            nameLb:setPosition(poxTb[k][1],200)
            bg:addChild(nameLb)

            local numLb = GetTTFLabel("x"..tostring(v.num),fontSize)
            numLb:setAnchorPoint(ccp(0.5,0.5))
            numLb:setPosition(poxTb[k][1],34)
            bg:addChild(numLb)
            if selectIndex ~= k then
                selectSp:setVisible(false)
            end
        end
    elseif self.showType == "badge" then
        local lbDescription=GetTTFLabelWrap(getlocal("tactical_chip_attTip"),fontSize,CCSize(self.dialogWidth - 20, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        lbDescription:setAnchorPoint(ccp(0.5,0))
        lbDescription:setPosition(self.dialogWidth*0.5,60)
        self.bgLayer:addChild(lbDescription)
        
        self.blackBg:setPositionY(self.blackBg:getPositionY() + lbDescription:getContentSize().height+5)
        self.blackBg:setContentSize(CCSizeMake(self.blackBg:getContentSize().width,self.blackBg:getContentSize().height - lbDescription:getContentSize().height-5))

        print("selectIndex==",selectIndex)
        local badgeId = selectTb[selectIndex].key
        local badgeCfg = medalVoApi:getMedalCfgByType(badgeId)
        local badgeCfgId = "mw"..RemoveFirstChar(RemoveFirstChar(selectTb[selectIndex].key))
        local attCfg = medalVoApi:getMedalAttByLvAndRank(badgeCfgId,1,0)
 
        local bg = CCSprite:createWithSpriteFrameName("acwnxp_bgSmall_v3.jpg")
        bg:setAnchorPoint(ccp(0.5,0))
        bg:setPosition(self.blackBg:getContentSize().width*0.5,self.blackBg:getContentSize().height-bg:getContentSize().height)
        self.blackBg:addChild(bg)

        local strongLb = GetTTFLabel(getlocal("superEquip_infoStrong",{medalVoApi:getMedalStrong(badgeCfgId,1,nil)}),fontSize)
        strongLb:setAnchorPoint(ccp(1,0.5))
        strongLb:setPosition(ccp(bg:getPositionX() + bg:getContentSize().width*0.5, bg:getPositionY() - 15))
        self.blackBg:addChild(strongLb)

        local attLb = GetTTFLabelWrap(medalVoApi:getMedalNameByType(badgeCfgId)..":",fontSize,CCSizeMake(bg:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        attLb:setAnchorPoint(ccp(0,0.5))
        attLb:setPosition(bg:getPositionX() - bg:getContentSize().width*0.5,bg:getPositionY() - 15)
        self.blackBg:addChild(attLb)
        attLb:setColor(G_ColorBlue)

        local tvH = bg:getPositionY() - 30
        local function tvCallBack(handler, fn, idx, cel)
            if fn == "numberOfCellsInTableView" then
                if attCfg then
                    return math.ceil(SizeOfTable(attCfg)/2)
                end
                return 0
            elseif fn == "tableCellSizeForIndex" then
                return CCSizeMake(self.blackBg:getContentSize().width, tvH/math.ceil(SizeOfTable(attCfg)/2))
            elseif fn == "tableCellAtIndex" then
                local cell = CCTableViewCell:new()
                cell:autorelease()
                local attPosY = tvH/math.ceil(SizeOfTable(attCfg)/2) * 0.5
                for i=1,2 do
                    local index = idx * 2 + i
                    badgeCfgId = "mw"..RemoveFirstChar(RemoveFirstChar(selectTb[selectIndex].key))
                    attCfg = medalVoApi:getMedalAttByLvAndRank(badgeCfgId,1,0)
                    if i <= SizeOfTable(attCfg) then
                        local valueType = index
                        local name,pic = medalVoApi:getAttrByType(valueType)
                        local curValueStr=((attCfg[valueType] or 0)*100).."%"

                        local attNameLb = GetTTFLabel(getlocal(name),fontSize)
                        attNameLb:setAnchorPoint(ccp(0,0.5))
                        cell:addChild(attNameLb)

                        local attValueLb = GetTTFLabel("+"..curValueStr,fontSize)
                        attValueLb:setAnchorPoint(ccp(0,0.5))
                        attValueLb:setColor(G_ColorEquipGreen)
                        cell:addChild(attValueLb)

                        if i == 2 then
                            attNameLb:setPosition(self.blackBg:getContentSize().width*0.5+20,attPosY)
                        else
                            attNameLb:setPosition(20,attPosY)
                        end
                        attValueLb:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width,attNameLb:getPositionY())
                    end
                end
                return cell
            elseif fn == "ccTouchBegan" then
                return true
            elseif fn == "ccTouchMoved" then
            elseif fn == "ccTouchEnded" then
            end
        end
        local hd = LuaEventHandler:createHandler(tvCallBack)
        local tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.blackBg:getContentSize().width, tvH), nil)
        tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
        tv:setMaxDisToBottomOrTop(80)
        tv:setPosition(0, 0)
        self.blackBg:addChild(tv)

        local function selectFun(tag)
            if selectIndex ~= tag then
                selectIndex = tag
                for k,v in pairs(selectTb) do
                    local selectSp = tolua.cast(bg:getChildByTag(10+k),"CCSprite")
                    if k == tag then
                        selectSp:setVisible(true)
                    else
                        selectSp:setVisible(false)
                    end
                end
                local badgeId = selectTb[selectIndex].key
                local badgeCfgId = "mw"..RemoveFirstChar(RemoveFirstChar(selectTb[selectIndex].key))
                if badgeId then
                    tv:reloadData()
                    local nameStr = medalVoApi:getMedalNameByType(badgeCfgId)
                    attLb:setString(nameStr..":")
                    strongLb:setString(getlocal("superEquip_infoStrong",{medalVoApi:getMedalStrong(badgeCfgId,1,nil)}))
                end
            end
        end
        local poxTb
        --设置位置
        local awardTbSize = SizeOfTable(selectTb)
        if awardTbSize == 3 then
            poxTb = {{bg:getContentSize().width/2,bg:getContentSize().height-100},{bg:getContentSize().width/5,110},{bg:getContentSize().width/5*4,110}}
        elseif awardTbSize == 2 then
            poxTb = {{bg:getContentSize().width/4,bg:getContentSize().height/2},{bg:getContentSize().width/4 * 3,bg:getContentSize().height/2} }
        end
        
        for k,v in pairs(selectTb) do
            local selectBg = CCSprite:createWithSpriteFrameName("acwnxp_select_circleBg_v3.png")
            selectBg:setAnchorPoint(ccp(0.5,0.5))
            selectBg:setPosition(ccp(poxTb[k][1],poxTb[k][2]))
            bg:addChild(selectBg)

            local selectSp = CCSprite:createWithSpriteFrameName("acwnxp_select_circle_v3.png")
            selectSp:setAnchorPoint(ccp(0.5,0.5))
            selectSp:setPosition(ccp(poxTb[k][1],poxTb[k][2]))
            bg:addChild(selectSp)
            selectSp:setTag(10+k)

            local fIcon = medalVoApi:getMedalFragmentIcon(v.key,false,selectFun)
            fIcon:setAnchorPoint(ccp(0.5,0.5))
            fIcon:setPosition(ccp(poxTb[k][1],poxTb[k][2]))
            fIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
            fIcon:setScale(0.85)
            bg:addChild(fIcon)
            fIcon:setTag(k)

            local nameLb = GetTTFLabelWrap(medalVoApi:getMedalFragmentName(v.key),fontSize,CCSizeMake(263,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
            nameLb:setAnchorPoint(ccp(0.5,0))
            nameLb:setPosition(poxTb[k][1],fIcon:getPositionY()+fIcon:getContentSize().height/2+25)
            bg:addChild(nameLb)

            local numLb = GetTTFLabel("x"..tostring(v.num),fontSize)
            numLb:setAnchorPoint(ccp(0.5,0.5))
            numLb:setPosition(poxTb[k][1],fIcon:getPositionY()-fIcon:getContentSize().height/2-30)
            bg:addChild(numLb)
            
            if selectIndex ~= k then
                selectSp:setVisible(false)
            end
        end
    else
        local function selectFun(object,name,tag)
            if selectIndex ~= tag then
                selectIndex = tag
                for k,v in pairs(selectTb) do
                    local bg = tolua.cast(self.blackBg:getChildByTag(k),"CCSprite")
                    if bg then
                        local nameLb = tolua.cast(bg:getChildByTag(1),"CCLabelTTF")
                        local nameLb2 = tolua.cast(bg:getChildByTag(4),"CCLabelTTF")
                        local maskSp = tolua.cast(bg:getChildByTag(2),"CCSprite")
                        local selectSp = tolua.cast(bg:getChildByTag(3),"CCSprite")
                        if k == tag then
                            nameLb:setColor(G_orangeBtnColor)
                            nameLb2:setColor(G_orangeBtnColor)
                            selectSp:setVisible(true)
                            maskSp:setVisible(false)
                        else
                            nameLb:setColor(G_tabTitleColorSelected)
                            nameLb2:setColor(G_tabTitleColorSelected)
                            selectSp:setVisible(false)
                            maskSp:setVisible(true)
                        end
                    end
                end
            end
        end
        local poxY = self.blackBg:getContentSize().height - 5
        for k,v in pairs(selectTb) do
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
            local bg=LuaCCSprite:createWithSpriteFrameName("acwnxp_bgSmall_v2.jpg",selectFun)
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            bg:setAnchorPoint(ccp(0.5,1))
            bg:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
            bg:setPosition(self.blackBg:getContentSize().width*0.5,poxY)
            self.blackBg:addChild(bg)
            bg:setTag(k)

            local skinCfg = boatSkinVoApi:getSkinCfg(v)
            if skinCfg then
                local skinPic,showSkinFlag = boatSkinVoApi:getFleetPicWithSkin(3,nil,v)
                if showSkinFlag==true then
                    self.plistTb = boatSkinVoApi:loadInfoSkinPlist(skinCfg.shipId)
                    local fleetBigSp = CCSprite:createWithSpriteFrameName(skinPic)
                    fleetBigSp:setAnchorPoint(ccp(0.5,0.5))
                    fleetBigSp:setPosition(bg:getContentSize().width*0.5,bg:getContentSize().height*0.5)
                    fleetBigSp:setScale(0.8)
                    bg:addChild(fleetBigSp)
                end
            end

            local function logFun(tag,object)
                local acVo = acWnxpVoApi:getAcVo()
                if acVo and acVo.acCfg then
                    local reportCfg = acVo.acCfg["report"..tag]
                    if reportCfg then
                        local report=G_Json.decode(reportCfg)
                        local data={data={report=report},isAttacker=true,isReport=true}
                        battleScene:initData(data)
                    end
                end
            end
            local playItem = GetButtonItem("acwnxp_play.png", "acwnxp_playDown.png", "acwnxp_playDown.png", logFun,k)
            playItem:setAnchorPoint(ccp(1,1))
            local playBtn = CCMenu:createWithItem(playItem)
            playBtn:setPosition(bg:getContentSize().width-10,bg:getContentSize().height-10)
            playBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
            bg:addChild(playBtn)

            local function tmpFunc()
          
            end
            local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("acwnxp_mask.png",CCRect(3, 3, 2, 2),tmpFunc)
            maskSp:setContentSize(bg:getContentSize())
            maskSp:setPosition(getCenterPoint(bg))
            bg:addChild(maskSp)
            maskSp:setOpacity(200)
            maskSp:setTag(2)

            local selectSp = LuaCCScale9Sprite:createWithSpriteFrameName("acwnxp_selectBox.png",CCRect(46, 30, 1, 2),tmpFunc)
            selectSp:setContentSize(CCSizeMake(bg:getContentSize().width+16,bg:getContentSize().height+16))
            selectSp:setPosition(getCenterPoint(bg))
            bg:addChild(selectSp)
            selectSp:setTag(3)

            local nameLb = GetTTFLabelWrap(boatSkinVoApi:getSkinName(v),fontSize,CCSizeMake(bg:getContentSize().width-85,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            nameLb:setAnchorPoint(ccp(0,1))
            nameLb:setPosition(20,bg:getContentSize().height-5)
            bg:addChild(nameLb)
            nameLb:setTag(1)
            local nameStr = ""
            if skinCfg and skinCfg.shipId then
                nameStr = getlocal(tankCfg[tonumber(RemoveFirstChar(skinCfg.shipId))].name)
            end
            local nameLb2 = GetTTFLabelWrap(nameStr,fontSize,CCSizeMake(bg:getContentSize().width-85,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            nameLb2:setAnchorPoint(ccp(0,1))
            nameLb2:setPosition(20,nameLb:getPositionY()-nameLb:getContentSize().height-5)
            bg:addChild(nameLb2)
            nameLb2:setTag(4)
            if selectIndex == k then
                nameLb:setColor(G_orangeBtnColor)
                nameLb2:setColor(G_orangeBtnColor)
                selectSp:setVisible(true)
                maskSp:setVisible(false)
            else
                nameLb:setColor(G_tabTitleColorSelected)
                nameLb2:setColor(G_tabTitleColorSelected)
                selectSp:setVisible(false)
                maskSp:setVisible(true)
            end

            local skinAddAtt=boatSkinVoApi:getSkinAddAtt(v)
            if (#skinAddAtt)>0 then
                local attPosY = 60
                local nameW = G_getLS(70,160)
                local valueW = 65
                local attBgW = (nameW + valueW + 10)* 2
                local attBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
                attBg:setContentSize(CCSizeMake(attBgW,attPosY-2))
                attBg:setAnchorPoint(ccp(0,0))
                attBg:setPosition(ccp(bg:getContentSize().width - attBgW - 2,2))
                bg:addChild(attBg)
                attBg:setOpacity(180)
                for k,v in pairs(skinAddAtt) do
                    local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),fontSize,CCSizeMake(nameW,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)
                    attNameLb:setAnchorPoint(ccp(1,1))
                    bg:addChild(attNameLb)

                    local attValueLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1],v[2]),fontSize)
                    attValueLb:setAnchorPoint(ccp(0,0.5))
                    attValueLb:setColor(G_ColorEquipGreen)
                    bg:addChild(attValueLb)

                    if k%2 == 0 then
                        attNameLb:setPosition(bg:getContentSize().width - valueW,attPosY)
                    else
                        attNameLb:setPosition(bg:getContentSize().width - valueW*2 - nameW - 10,attPosY)
                    end
                    attValueLb:setPosition(attNameLb:getPositionX(),attNameLb:getPositionY()-attNameLb:getContentSize().height/2)
                    if k%2 == 0 then
                        attPosY = attPosY - attNameLb:getContentSize().height - 10
                    end
                end
            end
            poxY = poxY - 255
        end
    end

    local function funcHandler()
        if callBack then
            callBack(selectIndex)
        end
        self:close()
    end
    local btnItem = GetButtonItem("ac_hzdl_btn1.png","ac_hzdl_btn2.png","ac_hzdl_btn2.png",funcHandler,nil,btnStr,fontSize)
    btnItem:setAnchorPoint(ccp(0.5,0.5))
    local btnMenu = CCMenu:createWithItem(btnItem)
    btnMenu:setPosition(self.dialogWidth*0.5,35)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(btnMenu)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function acWnxpSelectSD:dispose()
    if self.plistTb then
        spriteController:removePlist(self.plistTb.plist)
        spriteController:removeTexture(self.plistTb.png)
        self.plistTb = nil
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.dialogWidth = nil
    self.dialogHeight = nil
    self.showType = nil
    self = nil
end




