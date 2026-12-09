#include <cctype>
#include <iostream>
#include <map>
#include <stdexcept>
#include <string>

std::string decode(const std::string& text) {
    std::string output;
    for (size_t i = 0; i < text.size(); i++) {
        if (text[i] == '%') {
            if (i + 2 >= text.size() || !std::isxdigit(static_cast<unsigned char>(text[i+1])) || !std::isxdigit(static_cast<unsigned char>(text[i+2]))) throw std::runtime_error("Invalid percent escape");
            output += static_cast<char>(std::stoi(text.substr(i+1, 2), nullptr, 16));
            i += 2;
        } else output += text[i] == '+' ? ' ' : text[i];
    }
    return output;
}

int main(int argc, char** argv) {
    if (argc != 3 || std::string(argv[1]) != "magnet_parse" || std::string(argv[2]).rfind("magnet:?", 0) != 0) return 1;
    std::string query = std::string(argv[2]).substr(8);
    query = query.substr(0, query.find('#'));
    std::map<std::string, std::string> parameters;
    for (size_t begin = 0; begin <= query.size();) {
        auto end = query.find('&', begin);
        auto field = query.substr(begin, end == std::string::npos ? end : end - begin);
        auto separator = field.find('=');
        if (separator != std::string::npos) parameters[decode(field.substr(0, separator))] = decode(field.substr(separator + 1));
        if (end == std::string::npos) break;
        begin = end + 1;
    }
    const auto& topic = parameters["xt"];
    if (topic.rfind("urn:btih:", 0) != 0 || topic.size() <= 9) return 1;
    std::cout << "Tracker URL: " << parameters["tr"] << "\nInfo Hash: " << topic.substr(9) << '\n';
}
