LabelTTFWrapWithOutline = class("LabelTTFWrapWithOutline", function ()
    return CCLabelTTF:create()
end)

function LabelTTFWrapWithOutline:ctor(str, fontSize, isBold, color, outlineColor, dimensions, alignment)
    self.str = str or "nil"
    self.str = string.gsub(self.str, "<rayimg>", "")
    if G_isIOS() and G_curPlatName() == "11" and G_Version < 10 then
        self.str = self.str.."\n"
    end
    if G_isIOS() and G_curPlatName() == "4" and G_Version == 4 then
        self.str = self.str.."\n"
    end

    self.fontName = (isBold == true) and "Helvetica-bold" or "Helvetica"
    self.fontSize = fontSize
    self.color = color
    self.outlineColor = outlineColor

    local hAlignment, vAlignment = kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop
    if alignment and alignment.h then
        hAlignment = alignment.h
    end
    if alignment and alignment.v then
        vAlignment = alignment.v
    end
    
    if G_getCurChoseLanguage() == "ar" and hAlignment ~= kCCTextAlignmentCenter then
        hAlignment = kCCTextAlignmentRight
    end

    self.hAlignment = hAlignment
    self.vAlignment = vAlignment
    self.dimensions = dimensions

    self:setString(self.str)
    self:setFontSize(self.fontSize)
    self:setFontName(self.fontName)
    self:setOpacity(0)
    self:setDimensions(self.dimensions)
    self:setHorizontalAlignment(self.hAlignment)
    self:setVerticalAlignment(self.vAlignment)

    self:registerScriptHandler(function(event) --这个版本只能收到这两个
        if event == "enter" then
            self:onEnter()
            self:onEnterLater()
        elseif event == "exit" then
            self:onExitBefore()
            self:onExit()
        end
    end)
end

function LabelTTFWrapWithOutline:onEnterLater()
end

function LabelTTFWrapWithOutline:onEnter()
    self.mainLabel = CCLabelTTF:create(self.str, self.fontName, self.fontSize, self.dimensions, self.hAlignment, self.vAlignment)
    self.mainLabel:setAnchorPoint(ccp(0.5, 0.5))
    self.mainLabel:setPosition(getCenterPoint(self))
    self.mainLabel:setColor(self.color)
    self:addChild(self.mainLabel, 2)

    local cx, cy = self.mainLabel:getPositionX(), self.mainLabel:getPositionY()
    local ox = 2 --描边文字像素偏移量

    self.postion = {{-ox, 0}, {ox, 0}, {0, -ox}, {0, ox}}

    self.outlineLabelTb = {}

    for k = 1, 4 do
        local outlineLabel = CCLabelTTF:create(self.str, self.fontName, self.fontSize, self.dimensions, self.hAlignment, self.vAlignment)
        outlineLabel:setAnchorPoint(ccp(0.5, 0.5))
        outlineLabel:setPosition(cx + self.postion[k][1], cy + self.postion[k][2])
        outlineLabel:setColor(self.outlineColor)
        self:addChild(outlineLabel)

        self.outlineLabelTb[k] = outlineLabel
    end
end

function LabelTTFWrapWithOutline:setColor(color)
    self.color = color

    if self.mainLabel and tolua.cast(self.mainLabel, "CCLabelTTF") then
        self.mainLabel:setColor(color)    
    end
end

function LabelTTFWrapWithOutline:setOutlineTextColor(color)
    self.outlineColor = color

    if self.outlineLabelTb and next(self.outlineLabelTb) then
        for k, v in pairs(self.outlineLabelTb) do
            local outlineLabel = tolua.cast(v, "CCLabelTTF")
            if outlineLabel then
                outlineLabel:setColor(color)
            end
        end    
    end
end

function LabelTTFWrapWithOutline:setString(str)
    self.str = str

    G_getSuperMethod(self, "setString")(self, str)

    if self.mainLabel and tolua.cast(self.mainLabel, "CCLabelTTF") then
        self.mainLabel:setString(str)
        self.mainLabel:setPosition(getCenterPoint(self))
    end

    if self.outlineLabelTb and next(self.outlineLabelTb) then
        local cx, cy = self.mainLabel:getPositionX(), self.mainLabel:getPositionY()
        
        for k = 1, 4 do
            local outlineLabel = tolua.cast(self.outlineLabelTb[k], "CCLabelTTF")
            if outlineLabel then
                outlineLabel:setString(str)
                outlineLabel:setPosition(cx + self.postion[k][1], cy + self.postion[k][2])
            end
        end
    end
end

function LabelTTFWrapWithOutline:tick()

end

function LabelTTFWrapWithOutline:onExitBefore()

end

function LabelTTFWrapWithOutline:onExit()
    self.str = nil
    self.str = nil
    self.fontName = nil
    self.fontSize = nil
    self.color = nil
    self.outlineColor = nil
    self.outlineLabelTb = nil
    self.hAlignment = nil
    self.vAlignment = nil
    self.dimensions = nil
end