shipFormationInfoDialog=commonDialog:new()
function shipFormationInfoDialog:new(strTb, funKey) 
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    nc.strTb = strTb
    nc.funKey = funKey

    return nc
end

function shipFormationInfoDialog:dispose()
    self.layerNum = nil
    G_rj("public/shipFormation/ship_fm_inbg.jpg")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function shipFormationInfoDialog:initBg()
    local str = "public/shipFormation/ship_fm_inbg.jpg"
    local xxBkg =CCSprite:create(str)
    xxBkg:setAnchorPoint(ccp(0.5,1))
    xxBkg:setPosition(G_SW / 2,G_SH- 79 - 120)
    self.bgLayer:addChild(xxBkg)
    self.bkg = xxBkg
end

function shipFormationInfoDialog:initTableView()

    local tabStr={}
    local sizeH = 20
    if self.strTb then
        for k, v in pairs(self.strTb) do
            table.insert(tabStr, v)
            local fSize = G_getLS(20, 18)
            local text1 = GetTTFLabelWrap(v,fSize,CCSizeMake(470,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,nil)
            sizeH = sizeH + 20 + G_getH(text1)
        end
    else
        local lbStr = "shipformation_info_des"
        for i=1,16 do
            table.insert(tabStr,getlocal(lbStr..i))
            local fSize,color = self:getSizeAndColor(i)
            local str = getlocal(lbStr..i)
            local text1 = GetTTFLabelWrap(str,fSize,CCSizeMake(470,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,nil)
            sizeH = sizeH + 20 + G_getH(text1)
        end
    end
    self.tabStr = tabStr
    self.sizeH = sizeH
    local banner
    if self.funKey == "ybtz" then
        banner = G_addSp_noPlist(self.bgLayer, "public/ybtz/ybtz_introBanner.jpg", ccp(G_SW*0.5, G_SH-79), {anchorCcp=ccp(0.5, 1)})
    else
        banner = G_addSp(self.bgLayer,ccp(G_SW/ 2,G_SH- 79),"ship_fm_b_wfzs.jpg",{anchorCcp = ccp(0.5,1)})
    end

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(500,550),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setPosition(ccp(70,220))
    self.bkg:addChild(self.tv)

    self.panelLineBg:setOpacity(0)
end


function shipFormationInfoDialog:eventHandler(handler,fn,idx,cel)
    local width = 500
    local size = CCSizeMake(width,self.sizeH)
    if fn=="numberOfCellsInTableView" then
        if(next(self.tabStr)==nil)then
            return 0
        end
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=size
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local lbHeight = 20
        for k,v in pairs(self.tabStr) do    
            local fSize,color = self:getSizeAndColor(k)
            if self.funKey == "ybtz" then
                fSize = G_getLS(20, 18)
                color = G_ColorWhite
            end
            local ltime = G_addWrapLb(cell,ccp(19,self.sizeH - lbHeight),v,G_getLS(fSize,fSize),470, {fColor = color,anchorCcp=ccp(0,1), lbType="left", childNum=1})
            lbHeight = lbHeight + G_getH(ltime) + 20
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function shipFormationInfoDialog:getSizeAndColor(k)
    local fSize 
    local color
    local colorArr = {1,7,12}
    if G_table_contains(colorArr,k) then
        fSize = 22
        color = ccc3(183,247,255)
    else
        fSize = 20
        color = G_ColorWhite
    end
    return fSize,color
end

function shipFormationInfoDialog:updateCell()
   
end

function shipFormationInfoDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

